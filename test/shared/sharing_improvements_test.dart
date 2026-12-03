import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/share/share_content_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/system/desktop/desktop_launch_selection.dart';
import 'package:zap/shared/services/system/locale/locale_service.dart';
import 'get_storage_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('text validation uses bytes and accepts exactly 64 KiB', () {
    expect(ShareContentService.validate('a' * 65536, ShareContentKind.text),
        isNull);
    expect(ShareContentService.validate('a' * 65537, ShareContentKind.text),
        isNotNull);
    expect(ShareContentService.validate('😀' * 16385, ShareContentKind.text),
        isNotNull);
    expect(
        ShareContentService.validate('  ', ShareContentKind.text), isNotNull);
    for (final invalid in [
      'file:///secret',
      'javascript:alert(1)',
      'https://',
      'https://example.com with spaces'
    ]) {
      expect(ShareContentService.validate(invalid, ShareContentKind.link),
          isNotNull);
    }
    expect(
        ShareContentService.validate(
            'https://example.com/a?q=1', ShareContentKind.link),
        isNull);
  });
  test('prepared payloads have unique paths and retain Unicode', () async {
    final directory =
        await Directory.systemTemp.createTemp('zap_content_test_');
    try {
      final service = ShareContentService();
      final a = await service.prepare('नमस्ते 👋', ShareContentKind.text,
          directory: directory);
      final b = await service.prepare('नमस्ते 👋', ShareContentKind.text,
          directory: directory);
      expect(a.path, isNot(b.path));
      expect(a.size, utf8.encode('नमस्ते 👋').length);
      expect(await ShareContentService.read(a.path!), 'नमस्ते 👋');
      final recovered = TransferRecoveryFile.fromJson(
          TransferRecoveryFile.fromShareableFile(a, 'id').toJson());
      expect(recovered.toShareableFile().contentKind, ShareContentKind.text);
      expect(recovered.toShareableFile().path, a.path);
    } finally {
      await directory.delete(recursive: true);
    }
  });
  test('old and malformed content metadata defaults to file', () {
    final base = {
      'name': 'note.txt',
      'size': 12,
      'id': 'id',
      'compressed': false
    };
    for (final kind in [null, 'unknown', 12, {}, []]) {
      expect(
          IncomingTransferMetadata.fromMap({...base, 'contentKind': kind})
              .contentKind,
          ShareContentKind.file);
    }
    expect(
        IncomingTransferMetadata.fromMap({...base, 'contentKind': 'link'})
            .contentKind,
        ShareContentKind.link);
    final metadata = TransferHistoryMetadata(
        historyId: 'id', contentKind: ShareContentKind.link);
    expect(TransferHistoryMetadata.fromJson(metadata.toJson()).contentKind,
        ShareContentKind.link);
    expect(TransferHistoryMetadata.fromJson({'historyId': 'old'}).contentKind,
        ShareContentKind.file);
  });
  test('Hindi preference persists and unsupported locales fall back', () async {
    final storage = await initTestStorage('locale_improvements');
    final locale = LocaleService(storage: storage)..onInit();
    expect(locale.locale.value.languageCode, 'en');
    await locale.setLocale(const Locale('hi', 'IN'));
    expect(locale.locale.value.languageCode, 'hi');
    final restored = LocaleService(storage: storage)..onInit();
    expect(restored.locale.value.languageCode, 'hi');
    await locale.setLocale(const Locale('sw'));
    expect(locale.locale.value.languageCode, 'en');
  });
  test('leases are idempotent and isolated per transfer', () async {
    await ForegroundServiceManager.start(transferId: 'test:a');
    await ForegroundServiceManager.start(transferId: 'test:a');
    await ForegroundServiceManager.start(transferId: 'test:b');
    expect(ForegroundServiceManager.activeTransferIds, {'test:a', 'test:b'});
    await ForegroundServiceManager.stop(transferId: 'test:a');
    await ForegroundServiceManager.stop(transferId: 'test:a');
    expect(ForegroundServiceManager.isRunning, isTrue);
    await ForegroundServiceManager.stop(transferId: 'test:b');
    expect(ForegroundServiceManager.isRunning, isFalse);
  });
  test('desktop settings only persist successful native registration',
      () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final storage = await initTestStorage('desktop_improvements');
    const channel = MethodChannel('test/zap_desktop');
    var success = true;
    final calls = <String>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call.method);
      return success;
    });
    final service =
        DesktopIntegrationService(storage: storage, channel: channel);
    expect(service.closeToTray, isTrue);
    expect(service.startWithWindows, isFalse);
    expect(service.sendToEnabled, isFalse);
    await service.setSendTo(true);
    expect(service.sendToEnabled, isTrue);
    success = false;
    await expectLater(
        service.setSendTo(false), throwsA(isA<PlatformException>()));
    expect(service.sendToEnabled, isTrue);
    success = true;
    await service.setCloseToTray(false);
    expect(DesktopIntegrationService(storage: storage).closeToTray, isFalse);
    expect(calls, contains('configure'));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });
  test('service timeout interrupts each identity exactly once', () async {
    final interruptions = <String>[];
    for (final id in ['local', 'remote']) {
      await ForegroundServiceManager.start(
          transferId: id,
          onInterrupted: (reason) => interruptions.add('$id:$reason'));
    }
    ForegroundServiceManager.handleInterruption('background_service_timeout');
    ForegroundServiceManager.handleInterruption('background_service_timeout');
    expect(interruptions, [
      'local:background_service_timeout',
      'remote:background_service_timeout'
    ]);
    expect(ForegroundServiceManager.isRunning, isFalse);
  });
  test('desktop launch intake queues until workflow attaches', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);
    final storage = await initTestStorage('desktop_queue');
    const channel = MethodChannel('test/zap_queue');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(channel, (_) async => true);
    final service =
        DesktopIntegrationService(storage: storage, channel: channel);
    await service.initialize();
    await messenger.handlePlatformMessage(
        channel.name,
        const StandardMethodCodec().encodeMethodCall(
            const MethodCall('launch', ['C:\\folder with spaces\\नमस्ते.txt'])),
        (_) {});
    final received = <List<String>>[];
    service.onLaunch = (paths) async => received.add(paths);
    await service.drainLaunches();
    await service.drainLaunches();
    expect(received, [
      ['C:\\folder with spaces\\नमस्ते.txt']
    ]);
    messenger.setMockMethodCallHandler(channel, null);
  });
  test('Explorer intake retains folders and valid Unicode paths', () async {
    final root = await Directory.systemTemp.createTemp('zap_intake_');
    try {
      final folder =
          await Directory('${root.path}/folder with spaces').create();
      final nested = await Directory('${folder.path}/nested').create();
      final file =
          await File('${nested.path}/नमस्ते.txt').writeAsString('hello');
      final result = await DesktopLaunchSelection.fromPaths([
        folder.path,
        file.path,
        '${nested.path}/./नमस्ते.txt',
        '${root.path}/missing.txt',
      ]);
      expect(result.files, hasLength(1));
      expect(result.files.single.normalizedRelativePath, 'nested/नमस्ते.txt');
      expect(result.files.single.sourceRoot, folder.path);
      expect(result.unreadable, ['${root.path}/missing.txt']);
    } finally {
      await root.delete(recursive: true);
    }
  });
  test('English and Hindi catalogs have matching placeholder contracts', () {
    final en =
        jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync()) as Map;
    final hi =
        jsonDecode(File('lib/l10n/app_hi.arb').readAsStringSync()) as Map;
    final keys =
        en.keys.where((key) => !(key as String).startsWith('@')).toSet();
    expect(
        hi.keys.where((key) => !(key as String).startsWith('@')).toSet(), keys);
    for (final key in keys) {
      final placeholders =
          ((en['@$key'] as Map?)?['placeholders'] as Map?)?.keys;
      for (final placeholder in placeholders ?? <String>[]) {
        expect(hi[key], contains('{$placeholder}'), reason: key as String);
      }
    }
  });
}
