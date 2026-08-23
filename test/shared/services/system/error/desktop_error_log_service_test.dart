// ignore_for_file: depend_on_referenced_packages

import 'dart:io';
import 'dart:ui' show PlatformDispatcher;

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:zap/shared/services/system/error/desktop_error_log_io.dart'
    as errlog;
import 'package:zap/shared/services/system/error/desktop_error_log_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir =
        await Directory.systemTemp.createTemp('zap-desktop-error-log-test-');
    errlog.desktopErrorLogPlatformSupportOverride = true;
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
  });

  tearDown(() async {
    await errlog.resetForTest();
    errlog.desktopErrorLogPlatformSupportOverride = null;
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('formatErrorLogEntry', () {
    test('renders level | utc timestamp | error header', () {
      final entry = errlog.formatErrorLogEntry(
        level: 'fatal',
        error: StateError('boom'),
        now: DateTime.utc(2026, 8, 23, 12, 34, 56),
      );
      expect(
        entry,
        startsWith('fatal | 2026-08-23T12:34:56.000Z | Bad state: boom'),
      );
    });

    test('truncates stacks to 16 lines plus a truncation marker', () {
      final deepStack = StackTrace.fromString(
        List.generate(30, (i) => '#$i frame-$i').join('\n'),
      );
      final entry = errlog.formatErrorLogEntry(
        level: 'fatal',
        error: 'deep',
        stackTrace: deepStack,
        now: DateTime.utc(2026),
      );
      final lines = entry.split('\n');
      expect(lines.length, 18); // header + 16 kept + truncation marker
      expect(lines.last, '[stack truncated: 14 more lines]');
    });

    test('keeps short stacks intact and omits the marker', () {
      final entry = errlog.formatErrorLogEntry(
        level: 'flutter',
        error: 'shallow',
        stackTrace: StackTrace.fromString('#0 only-frame'),
        now: DateTime.utc(2026),
      );
      final lines = entry.split('\n');
      expect(lines.length, 2);
      expect(lines[1], '#0 only-frame');
    });
  });

  group('handler chaining', () {
    test('appends to file then invokes prior handlers and propagates result',
        () async {
      var flutterCalls = 0;
      var platformCalls = 0;
      void sentinelFlutter(FlutterErrorDetails details) => flutterCalls++;
      bool sentinelPlatform(Object error, StackTrace stack) {
        platformCalls += 1;
        return false;
      }

      FlutterError.onError = sentinelFlutter;
      PlatformDispatcher.instance.onError = sentinelPlatform;

      await errlog.ensureInitialized(directoryOverride: tempDir);
      FlutterError.onError!(
          const FlutterErrorDetails(exception: 'flutter-boom'));
      final handled = PlatformDispatcher.instance.onError!
          .call('platform-boom', StackTrace.empty);
      await errlog.flush();

      expect(flutterCalls, 1);
      expect(platformCalls, 1);
      expect(handled, isFalse);

      final logText = await File(errlog.activeLogFilePath!).readAsString();
      expect(logText, contains('flutter | '));
      expect(logText, contains('flutter-boom'));
      expect(logText, contains('platform | '));
      expect(logText, contains('platform-boom'));

      await errlog.resetForTest();
      expect(identical(FlutterError.onError, sentinelFlutter), isTrue);
      expect(identical(PlatformDispatcher.instance.onError, sentinelPlatform),
          isTrue);
    });
  });

  group('rotation', () {
    test('rotates at the size cap keeping at most two generations', () async {
      await errlog.ensureInitialized(directoryOverride: tempDir);
      final payload = 'y' * 10240;
      final stack = StackTrace.fromString('#0 filler');

      for (var i = 0; i < 60; i += 1) {
        errlog.recordUncaught('$payload-batch1-$i', stack);
      }
      await errlog.flush();

      final dirPath = p.join(tempDir.path, 'logs');
      final firstRotated = File(p.join(dirPath, 'zap-error.log.1'));
      expect(await firstRotated.exists(), isTrue);
      expect(File(errlog.activeLogFilePath!).lengthSync(),
          lessThanOrEqualTo(512 * 1024));

      for (var i = 0; i < 60; i += 1) {
        errlog.recordUncaught('$payload-batch2-$i', stack);
      }
      await errlog.flush();

      expect(await File(p.join(dirPath, 'zap-error.log.1')).exists(), isTrue);
      expect(await File(p.join(dirPath, 'zap-error.log.2')).exists(), isTrue);
      expect(
        await File(p.join(dirPath, 'zap-error.log.3')).exists(),
        isFalse,
      );
      final activeText = await File(errlog.activeLogFilePath!).readAsString();
      expect(activeText, isNot(contains('batch1')));
      expect(activeText, contains('batch2'));
    });

    test('drops oldest queued entries beyond the queue cap', () async {
      await errlog.ensureInitialized(directoryOverride: tempDir);
      final stack = StackTrace.fromString('#0 filler');

      for (var i = 0; i < 2100; i += 1) {
        errlog.recordUncaught('queue-$i', stack);
      }
      await errlog.flush();

      final activeText = await File(errlog.activeLogFilePath!).readAsString();
      expect(activeText, contains('[entry_dropped]'));
      expect(activeText, isNot(contains('queue-0\n')));
      expect(activeText, contains('queue-2099'));
    });
  });

  group('platform gating', () {
    test('is a full no-op when desktop support is off', () async {
      final priorFlutterHandler = FlutterError.onError;
      final priorPlatformHandler = PlatformDispatcher.instance.onError;

      errlog.desktopErrorLogPlatformSupportOverride = false;
      await errlog.ensureInitialized(directoryOverride: tempDir);
      errlog.recordUncaught('should-not-persist', StackTrace.empty);
      await errlog.flush();

      expect(errlog.activeLogFilePath, isNull);
      expect(
        await Directory(p.join(tempDir.path, 'logs')).exists(),
        isFalse,
      );
      expect(identical(FlutterError.onError, priorFlutterHandler), isTrue);
      expect(
        identical(PlatformDispatcher.instance.onError, priorPlatformHandler),
        isTrue,
      );
    });
  });

  group('facade wiring', () {
    test('resolves the log directory through path_provider', () async {
      await DesktopErrorLog.ensureInitialized();
      DesktopErrorLog.recordUncaught('facade-boom', StackTrace.empty);
      await errlog.flush();

      final expected = File(p.join(tempDir.path, 'logs', 'zap-error.log'));
      expect(await expected.exists(), isTrue);
      expect(await expected.readAsString(), contains('facade-boom'));
    });
  });
}

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.basePath);

  final String basePath;

  @override
  Future<String?> getTemporaryPath() async => basePath;

  @override
  Future<String?> getApplicationSupportPath() async => basePath;

  @override
  Future<String?> getLibraryPath() async => basePath;

  @override
  Future<String?> getApplicationDocumentsPath() async => basePath;

  @override
  Future<String?> getApplicationCachePath() async => basePath;

  @override
  Future<String?> getExternalStoragePath() async => basePath;

  @override
  Future<List<String>?> getExternalCachePaths() async => <String>[basePath];

  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) =>
      Future<List<String>?>.value(<String>[basePath]);

  @override
  Future<String?> getDownloadsPath() async => basePath;
}
