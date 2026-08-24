import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/platform_detector.dart';

const int _maxActiveLogBytes = 512 * 1024;
const int _maxRotatedGenerations = 2;
const int _maxStackLines = 16;
const int _maxQueuedEntries = 2048;
const String _logBaseName = 'zap-error.log';

bool _initialized = false;
bool _disabled = false;
bool _dropNoticeQueued = false;

@visibleForTesting
bool? desktopErrorLogPlatformSupportOverride;
Directory? _logDirectory;
File? _activeFile;
IOSink? _sink;
int _activeBytes = 0;
final List<String> _queue = <String>[];
Timer? _flushTimer;
Future<void> _pendingWrite = Future<void>.value();
void Function(FlutterErrorDetails)? _priorFlutterHandler;
bool Function(Object, StackTrace)? _priorPlatformHandler;
void Function(FlutterErrorDetails)? _installedFlutterHandler;
bool Function(Object, StackTrace)? _installedPlatformHandler;

/// Installs rotating-file error handlers for desktop builds.
///
/// [directoryOverride] exists for hermetic tests; production resolves the log
/// directory from path_provider's application support directory.
Future<void> ensureInitialized({Directory? directoryOverride}) async {
  if (_initialized || _disabled) return;
  _initialized = true;
  try {
    if (!_isSupported()) {
      _disabled = true;
      return;
    }
    _installHandlers();
    await _resolveDirectory(directoryOverride);
  } catch (error) {
    _disable('[DesktopErrorLog] init failed: $error');
  }
}

void recordUncaught(Object error, StackTrace stackTrace) {
  if (_disabled || !_initialized || !_isSupported()) return;
  try {
    _enqueue(level: 'fatal', error: error, stackTrace: stackTrace);
  } catch (_) {}
}

String? get activeLogFilePath => _activeFile?.path;

@visibleForTesting
Future<void> flush() => _flush();

@visibleForTesting
Future<void> resetForTest() async {
  _flushTimer?.cancel();
  _flushTimer = null;
  try {
    await _pendingWrite;
  } catch (_) {}
  await _closeSink();
  if (identical(FlutterError.onError, _installedFlutterHandler)) {
    FlutterError.onError = _priorFlutterHandler;
  }
  if (identical(
      PlatformDispatcher.instance.onError, _installedPlatformHandler)) {
    PlatformDispatcher.instance.onError = _priorPlatformHandler;
  }
  _priorFlutterHandler = null;
  _priorPlatformHandler = null;
  _installedFlutterHandler = null;
  _installedPlatformHandler = null;
  _queue.clear();
  _dropNoticeQueued = false;
  _logDirectory = null;
  _activeFile = null;
  _activeBytes = 0;
  _initialized = false;
  _disabled = false;
}

@visibleForTesting
String formatErrorLogEntry({
  required String level,
  required Object error,
  StackTrace? stackTrace,
  DateTime? now,
}) {
  final timestamp = (now ?? DateTime.now()).toUtc().toIso8601String();
  final header = '$level | $timestamp | $error';
  if (stackTrace == null) return header;
  final lines = stackTrace.toString().split('\n');
  final kept = lines.take(_maxStackLines).toList();
  final suffix = lines.length > _maxStackLines
      ? '\n[stack truncated: ${lines.length - _maxStackLines} more lines]'
      : '';
  return '$header\n${kept.join('\n')}$suffix';
}

bool _isSupported() =>
    desktopErrorLogPlatformSupportOverride ?? PlatformDetector.isDesktop;

void _installHandlers() {
  _priorFlutterHandler = FlutterError.onError;
  _priorPlatformHandler = PlatformDispatcher.instance.onError;
  void installedFlutter(FlutterErrorDetails details) {
    try {
      _enqueue(
        level: 'flutter',
        error: details.exception,
        stackTrace: details.stack,
      );
    } catch (_) {}
    _priorFlutterHandler?.call(details);
  }

  bool installedPlatform(Object error, StackTrace stack) {
    try {
      _enqueue(level: 'platform', error: error, stackTrace: stack);
    } catch (_) {}
    final prior = _priorPlatformHandler;
    if (prior != null) return prior(error, stack);
    return true;
  }

  FlutterError.onError = installedFlutter;
  PlatformDispatcher.instance.onError = installedPlatform;
  _installedFlutterHandler = installedFlutter;
  _installedPlatformHandler = installedPlatform;
}

Future<void> _resolveDirectory(Directory? override) async {
  final baseDir = override ?? await getApplicationSupportDirectory();
  _logDirectory = Directory(p.join(baseDir.path, 'logs'));
  await _logDirectory!.create(recursive: true);
  _activeFile = File(p.join(_logDirectory!.path, _logBaseName));
  _activeBytes =
      await _activeFile!.exists() ? await _activeFile!.length() : 0;
}

void _enqueue({
  required String level,
  required Object error,
  StackTrace? stackTrace,
}) {
  if (_disabled) return;
  // Cap policy: always make room for the newest entry by evicting the
  // oldest; a single marker notes that history was truncated.
  if (_queue.length >= _maxQueuedEntries) {
    _queue.removeAt(0);
    if (!_dropNoticeQueued) {
      _dropNoticeQueued = true;
      _queue.add('[entry_dropped] queue reached $_maxQueuedEntries entries');
    }
  }
  _queue.add(formatErrorLogEntry(
    level: level,
    error: error,
    stackTrace: stackTrace,
  ));
  _scheduleFlush();
}

void _scheduleFlush() {
  _flushTimer ??= Timer(Duration.zero, () {
    _flushTimer = null;
    _flush();
  });
}

Future<void> _flush() {
  _flushTimer?.cancel();
  _flushTimer = null;
  _pendingWrite = _pendingWrite.then((_) => _writeQueue()).catchError(
    (Object error, StackTrace stackTrace) {
      try {
        Zap.log('[DesktopErrorLog] write failed: $error');
      } catch (_) {}
    },
  );
  return _pendingWrite;
}

Future<void> _writeQueue() async {
  if (_disabled) {
    _queue.clear();
    return;
  }
  if (_queue.isEmpty || _activeFile == null) return;
  final lines = List<String>.of(_queue);
  _queue.clear();
  _dropNoticeQueued = false;
  IOSink? sink = await _openSink();
  if (sink == null) return;
  for (final line in lines) {
    final bytes = utf8.encode('$line\n');
    if (_activeBytes + bytes.length > _maxActiveLogBytes) {
      await _rotate();
      sink = _activeSink ?? await _openSink();
      if (sink == null) return;
    }
    // Null-checked above on every path that reaches here.
    sink!.add(bytes);
    _activeBytes += bytes.length;
  }
  await sink!.flush();
}

/// Non-null view of [_sink]; null when no active file is open.
IOSink? get _activeSink => _sink;

Future<IOSink?> _openSink() async {
  final file = _activeFile;
  if (file == null) return null;
  if (!await file.exists()) {
    await file.create(recursive: true);
  }
  return _sink ??= file.openWrite(mode: FileMode.append);
}

Future<void> _rotate() async {
  await _closeSink();
  final dirPath = _logDirectory!.path;
  final oldest = File(p.join(dirPath, '$_logBaseName.$_maxRotatedGenerations'));
  if (await oldest.exists()) {
    await oldest.delete();
  }
  final previous = File(p.join(dirPath, '$_logBaseName.1'));
  if (await previous.exists()) {
    await previous.rename(oldest.path);
  }
  if (await _activeFile!.exists()) {
    await _activeFile!.rename(previous.path);
  }
  _sink = _activeFile!.openWrite(mode: FileMode.append);
  _activeBytes = 0;
}

Future<void> _closeSink() async {
  final sink = _sink;
  _sink = null;
  if (sink == null) return;
  try {
    await sink.flush();
  } catch (_) {}
  try {
    await sink.close();
  } catch (_) {}
}

void _disable(String reason) {
  _disabled = true;
  try {
    Zap.log(reason);
  } catch (_) {}
}
