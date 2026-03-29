// ignore_for_file: depend_on_referenced_packages

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer/telemetry/transfer_log_file_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tempDir;

  setUp(() async {
    tempDir = await Directory.systemTemp.createTemp('unishare-log-test-');
    PathProviderPlatform.instance = _FakePathProviderPlatform(tempDir.path);
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  group('TransferLogFileService', () {
    test('rotates and truncates logs when the active file grows too large',
        () async {
      final service = TransferLogFileService(
        maxCurrentLogBytes: 180,
        maxRotatedLogBytes: 180,
      );
      await service.init();

      for (var i = 0; i < 24; i += 1) {
        service.appendLine('entry-$i ${'x' * 24}');
      }

      await service.flush();

      final files = await service.getLogFiles();
      expect(files, isNotEmpty);

      final current = files.first;
      expect(await current.length(), lessThanOrEqualTo(180));
      final currentText = await current.readAsString();
      expect(currentText, contains('entry-23'));
      expect(currentText, isNot(contains('entry-0')));

      if (files.length > 1) {
        final rotated = files[1];
        expect(await rotated.length(), lessThanOrEqualTo(180));
        final rotatedText = await rotated.readAsString();
        expect(rotatedText, isNotEmpty);
        expect(rotatedText, isNot(contains('entry-23')));
      }
    });

    test('clears both active and rotated logs', () async {
      final service = TransferLogFileService(
        maxCurrentLogBytes: 120,
        maxRotatedLogBytes: 120,
      );
      await service.init();

      service.appendLine('entry-0 ${'x' * 30}');
      service.appendLine('entry-1 ${'x' * 30}');
      service.appendLine('entry-2 ${'x' * 30}');
      await service.flush();

      await service.clearLogs();

      final current = await service.getLogFile();
      expect(current, isNotNull);
      expect(await current!.length(), 0);

      final rotated = await service.getRotatedLogFile();
      expect(rotated, isNotNull);
      expect(await rotated!.length(), 0);
    });
  });
}

class _FakePathProviderPlatform extends PathProviderPlatform {
  _FakePathProviderPlatform(this.basePath);

  final String basePath;

  @override
  Future<String?> getApplicationDocumentsPath() async => basePath;

  @override
  Future<String?> getApplicationSupportPath() async => basePath;

  @override
  Future<String?> getApplicationCachePath() async => basePath;

  @override
  Future<String?> getLibraryPath() async => basePath;

  @override
  Future<String?> getTemporaryPath() async => basePath;

  @override
  Future<String?> getDownloadsPath() async => basePath;

  @override
  Future<List<String>?> getExternalCachePaths() async => <String>[basePath];

  @override
  Future<List<String>?> getExternalStoragePaths({StorageDirectory? type}) async =>
      <String>[basePath];

  @override
  Future<String?> getExternalStoragePath() async => basePath;
}
