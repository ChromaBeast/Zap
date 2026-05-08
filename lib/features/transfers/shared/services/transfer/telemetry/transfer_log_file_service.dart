import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class TransferLogFileService extends AppResource {
  static const _defaultCurrentLogBytes = 256 * 1024;
  static const _defaultRotatedLogBytes = 256 * 1024;
  static const _defaultFlushInterval = Duration(milliseconds: 400);
  static const _maxQueuedLines = 2048;

  final int maxCurrentLogBytes;
  final int maxRotatedLogBytes;

  File? _logFile;
  File? _rotatedLogFile;
  IOSink? _sink;
  int _currentLogBytes = 0;
  bool _dropNoticeQueued = false;
  final List<String> _queuedLines = <String>[];
  Future<void> _pendingWrite = Future<void>.value();
  Timer? _flushTimer;

  TransferLogFileService({
    this.maxCurrentLogBytes = _defaultCurrentLogBytes,
    this.maxRotatedLogBytes = _defaultRotatedLogBytes,
  })  : assert(maxCurrentLogBytes > 0),
        assert(maxRotatedLogBytes > 0);

  Future<TransferLogFileService> init() async {
    if (kIsWeb) return this;

    final appDir = await getApplicationDocumentsDirectory();
    final logDir = Directory(p.join(appDir.path, 'AppResources', 'logs'));
    if (!await logDir.exists()) {
      await logDir.create(recursive: true);
    }

    _logFile = File(p.join(logDir.path, 'log.txt'));
    _rotatedLogFile = File(p.join(logDir.path, 'log.1.txt'));
    if (!await _logFile!.exists()) {
      await _logFile!.create(recursive: true);
    }
    _currentLogBytes = await _logFile!.length();
    _sink ??= _logFile!.openWrite(mode: FileMode.append);

    return this;
  }

  String? get logFilePath => _logFile?.path;

  Future<File?> getLogFile() async {
    if (kIsWeb) return null;
    if (_logFile == null) {
      await init();
    }
    return _logFile;
  }

  Future<File?> getRotatedLogFile() async {
    if (kIsWeb) return null;
    if (_rotatedLogFile == null) {
      await init();
    }
    return _rotatedLogFile;
  }

  Future<List<File>> getLogFiles() async {
    if (kIsWeb) return const <File>[];

    final files = <File>[];
    final current = await getLogFile();
    if (current != null &&
        await current.exists() &&
        await current.length() > 0) {
      files.add(current);
    }

    final rotated = await getRotatedLogFile();
    if (rotated != null &&
        await rotated.exists() &&
        await rotated.length() > 0) {
      files.add(rotated);
    }

    return files;
  }

  void appendLine(String line) {
    if (kIsWeb) return;

    if (_queuedLines.length >= _maxQueuedLines) {
      if (_dropNoticeQueued) return;
      _queuedLines.removeAt(0);
      _queuedLines.add(
        '[log_dropped] transfer log queue reached $_maxQueuedLines entries',
      );
      _dropNoticeQueued = true;
    } else {
      _queuedLines.add(line);
    }
    _scheduleFlush();
  }

  Future<void> clearLogs() async {
    if (kIsWeb) return;

    _pendingWrite = _pendingWrite.then((_) async {
      _flushTimer?.cancel();
      _flushTimer = null;
      _queuedLines.clear();
      _dropNoticeQueued = false;
      await _closeSink();
      final current = await getLogFile();
      final rotated = await getRotatedLogFile();
      for (final file in <File?>[current, rotated]) {
        if (file == null) continue;
        await file.writeAsString('', mode: FileMode.write, flush: true);
      }
      _currentLogBytes = 0;
    }).catchError((Object error, StackTrace stackTrace) {
      AppResources.log('TransferLogFileService: clear failed: $error');
    });

    await _pendingWrite;
  }

  Future<void> flush() async {
    _flushTimer?.cancel();
    _flushTimer = null;
    _pendingWrite = _pendingWrite.then((_) async {
      await _flushQueuedLines();
      await _closeSink();
    }).catchError((Object error, StackTrace stackTrace) {
      AppResources.log('TransferLogFileService: flush failed: $error');
    });
    await _pendingWrite;
  }

  @override
  void onClose() {
    _flushTimer?.cancel();
    unawaited(_closeSink());
    super.onClose();
  }

  void _scheduleFlush() {
    _flushTimer ??= Timer(_defaultFlushInterval, () {
      _flushTimer = null;
      _pendingWrite = _pendingWrite.then((_) async {
        await _flushQueuedLines();
      }).catchError((Object error, StackTrace stackTrace) {
        AppResources.log('TransferLogFileService: write failed: $error');
      });
    });
  }

  Future<void> _flushQueuedLines() async {
    if (_queuedLines.isEmpty) return;
    final file = await getLogFile();
    if (file == null) return;
    await _ensureSink(file);
    final lines = List<String>.from(_queuedLines);
    _queuedLines.clear();
    _dropNoticeQueued = false;
    for (final line in lines) {
      final bytesToWrite = utf8.encode('$line\n');
      await _rotateIfNeeded(file, bytesToWrite.length);
      _sink!.add(bytesToWrite);
      _currentLogBytes = _currentLogBytes + bytesToWrite.length;
    }
    await _sink?.flush();
  }

  Future<void> _ensureSink(File file) async {
    _sink ??= file.openWrite(mode: FileMode.append);
  }

  Future<void> _rotateIfNeeded(File file, int nextLineBytes) async {
    if (_currentLogBytes + nextLineBytes <= maxCurrentLogBytes) {
      return;
    }
    await _closeSink();
    final rotated = await getRotatedLogFile();
    if (rotated != null) {
      if (await rotated.exists()) {
        await rotated.delete();
      }
      if (await file.exists()) {
        await file.rename(rotated.path);
      }
    }
    await file.create(recursive: true);
    _currentLogBytes = 0;
    _sink = file.openWrite(mode: FileMode.append);
  }

  Future<void> _closeSink() async {
    final sink = _sink;
    _sink = null;
    if (sink == null) return;
    await sink.flush();
    await sink.close();
  }
}
