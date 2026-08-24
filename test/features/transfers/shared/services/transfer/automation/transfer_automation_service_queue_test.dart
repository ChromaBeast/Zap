import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/automation/transfer_automation_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  late GetStorage storage;
  late Directory tempDir;

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    storage = await initTestStorage('transfer_automation_queue_test');
    tempDir = await Directory.systemTemp.createTemp('zap_automation_test_');
  });

  tearDown(() async {
    Zap.reset();
    if (tempDir.existsSync()) {
      await tempDir.delete(recursive: true);
    }
  });

  AutomationRule watchRule({
    String id = 'rule-1',
    bool enabled = true,
    AutomationFileCategory category = AutomationFileCategory.any,
    bool wifiOnly = false,
  }) {
    return AutomationRule(
      id: id,
      name: 'Watch folder',
      type: AutomationRuleType.watchFolder,
      fileCategory: category,
      enabled: enabled,
      watchFolderPath: '${tempDir.path}${Platform.pathSeparator}watch',
      targetDeviceId: 'device-target',
      wifiOnly: wifiOnly,
    );
  }

  Future<File> touchFile(String name) =>
      File('${tempDir.path}${Platform.pathSeparator}$name')
          .writeAsString('payload-$name');

  TransferAutomationService buildService() =>
      TransferAutomationService(storage: storage);

  test('ignores disabled rules and non-watch-folder rules', () async {
    final service = buildService();
    final file = await touchFile('a.txt');

    await service.maybeQueueWatchFolderFile(
      watchRule(enabled: false),
      file.path,
    );
    expect(service.queue, isEmpty);

    await service.maybeQueueWatchFolderFile(
      AutomationRule(
        id: 'rule-2',
        name: 'Auto receive',
        type: AutomationRuleType.autoReceive,
        fileCategory: AutomationFileCategory.any,
      ),
      file.path,
    );
    expect(service.queue, isEmpty);
  });

  test('ignores empty and missing file paths', () async {
    final service = buildService();

    await service.maybeQueueWatchFolderFile(watchRule(), '');
    await service.maybeQueueWatchFolderFile(
      watchRule(),
      '${tempDir.path}${Platform.pathSeparator}missing.txt',
    );

    expect(service.queue, isEmpty);
  });

  test('category filter gates which files are queued', () async {
    final service = buildService();
    final text = await touchFile('notes.txt');
    final photo = await touchFile('snapshot.jpg');

    await service.maybeQueueWatchFolderFile(
      watchRule(category: AutomationFileCategory.photos),
      text.path,
    );
    expect(service.queue, isEmpty);

    await service.maybeQueueWatchFolderFile(
      watchRule(category: AutomationFileCategory.photos),
      photo.path,
    );
    expect(service.queue, hasLength(1));
    expect(service.queue.single.filePath, photo.path);
  });

  test('does not queue the same file signature twice', () async {
    final service = buildService();
    final file = await touchFile('dup.bin');

    await service.maybeQueueWatchFolderFile(watchRule(), file.path);
    await service.maybeQueueWatchFolderFile(watchRule(), file.path);

    expect(service.queue, hasLength(1));
  });

  test('queued items carry rule metadata and survive a reload', () async {
    final service = buildService();
    final file = await touchFile('report.pdf');

    await service.maybeQueueWatchFolderFile(watchRule(), file.path);
    final item = service.queue.single;
    expect(item.ruleId, 'rule-1');
    expect(item.filePath, file.path);
    expect(item.targetDeviceId, 'device-target');
    expect(item.id, isNotEmpty);
    expect(item.signature, contains(file.path));
    expect(item.lastAttemptAt, isNull);

    final reloaded = buildService();
    reloaded.onInit();
    await settle();

    expect(reloaded.queue, hasLength(1));
    expect(reloaded.queue.single.filePath, file.path);
    expect(reloaded.queue.single.signature, item.signature);
  });

  test('sends queued file to an active target and remembers the signature',
      () async {
    final remote = _FakeRemoteShareWorkflow();
    final deviceService = _FakeDeviceService([
      _activeDevice(),
    ], sameNetwork: true);
    Zap.put<AuthService>(_FakeAuthService(uid: 'user-1'));
    Zap.put<DeviceService>(deviceService);
    Zap.put<RemoteShareWorkflow>(remote);
    final service = buildService();
    service.onInit();
    final rule = watchRule();
    await service.upsertRule(rule);
    final file = await touchFile('photo.jpg');

    await service.maybeQueueWatchFolderFile(rule, file.path);
    await settle();

    expect(remote.sentFiles, ['photo.jpg']);
    expect(remote.sentDeviceIds, ['device-target']);
    expect(service.queue, isEmpty);

    await service.maybeQueueWatchFolderFile(rule, file.path);
    await settle();

    expect(remote.sentFiles, ['photo.jpg']);
    expect(service.queue, isEmpty);
  });

  test('skips targets that are not recently active', () async {
    final remote = _FakeRemoteShareWorkflow();
    Zap.put<AuthService>(_FakeAuthService(uid: 'user-1'));
    Zap.put<DeviceService>(
      _FakeDeviceService([_activeDevice(lastSeenMinutesAgo: 30)]),
    );
    Zap.put<RemoteShareWorkflow>(remote);
    final service = buildService();
    service.onInit();
    final rule = watchRule();
    await service.upsertRule(rule);
    final file = await touchFile('a.txt');

    await service.maybeQueueWatchFolderFile(rule, file.path);
    await settle();

    expect(remote.sentFiles, isEmpty);
    expect(service.queue, hasLength(1));
  });

  test('wifi-only rules skip targets outside the local network', () async {
    final remote = _FakeRemoteShareWorkflow();
    final deviceService = _FakeDeviceService([
      _activeDevice(),
    ], sameNetwork: false);
    Zap.put<AuthService>(_FakeAuthService(uid: 'user-1'));
    Zap.put<DeviceService>(deviceService);
    Zap.put<RemoteShareWorkflow>(remote);
    final service = buildService();
    service.onInit();
    final rule = watchRule(wifiOnly: true);
    await service.upsertRule(rule);
    final file = await touchFile('clip.mp4');

    await service.maybeQueueWatchFolderFile(rule, file.path);
    await settle();

    expect(remote.sentFiles, isEmpty);
    expect(service.queue, hasLength(1));

    deviceService.sameNetwork = true;
    await service.upsertRule(rule);
    await settle();

    expect(remote.sentFiles, ['clip.mp4']);
    expect(service.queue, isEmpty);
  });

  test('drops queue items whose file disappeared before processing', () async {
    final service = buildService();
    final rule = watchRule();
    final file = await touchFile('ghost.txt');
    await service.maybeQueueWatchFolderFile(rule, file.path);
    expect(service.queue, hasLength(1));
    await file.delete();

    final remote = _FakeRemoteShareWorkflow();
    Zap.put<AuthService>(_FakeAuthService(uid: 'user-1'));
    Zap.put<DeviceService>(_FakeDeviceService([_activeDevice()]));
    Zap.put<RemoteShareWorkflow>(remote);
    await service.upsertRule(rule);
    await settle();

    expect(remote.sentFiles, isEmpty);
    expect(service.queue, isEmpty);
  });
}

Future<void> settle() async {
  for (var i = 0; i < 25; i += 1) {
    await Future<void>.delayed(const Duration(milliseconds: 2));
  }
}

DeviceModel _activeDevice({int lastSeenMinutesAgo = 0}) {
  return DeviceModel(
    id: 'device-target',
    name: 'Desktop',
    os: 'windows',
    lastSeen: DateTime.now().subtract(Duration(minutes: lastSeenMinutesAgo)),
    isOnline: true,
  );
}

class _FakeAuthService extends Fake implements AuthService {
  _FakeAuthService({required String uid}) : _user = _FakeUser(uid);
  final User _user;
  @override
  User? get currentUser => _user;

  @override
  void onInit() {}

  @override
  void onClose() {}
}

class _FakeUser extends Fake implements User {
  _FakeUser(this._uid);
  final String _uid;
  @override
  String get uid => _uid;
}

class _FakeDeviceService extends Fake implements DeviceService {
  _FakeDeviceService(List<DeviceModel> devices, {bool sameNetwork = true})
      : sameNetwork = sameNetwork {
    _devices.assignAll(devices);
  }

  final _devices = <DeviceModel>[].signal;
  bool sameNetwork;

  @override
  AppSignalList<DeviceModel> get myDevices => _devices;

  @override
  bool isLikelySameLocalNetwork(DeviceModel? device) => sameNetwork;

  @override
  void onInit() {}

  @override
  void onClose() {}
}

class _FakeRemoteShareWorkflow extends Fake implements RemoteShareWorkflow {
  final sentFiles = <String>[];
  final sentDeviceIds = <String>[];

  @override
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async {
    for (final file in files) {
      sentFiles.add(file.name);
      sentDeviceIds.add(device.id);
    }
  }

  @override
  void onInit() {}

  @override
  void onClose() {}
}
