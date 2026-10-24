import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';
import '../../../../../../support/smart_transfer_test_support.dart';

void main() {
  group('RemoteSendWorkflowService', () {
    late _FakeRemoteSendRuntime runtime;
    late RemoteSendWorkflowService service;

    setUp(() {
      runtime = _FakeRemoteSendRuntime();
      service = RemoteSendWorkflowService(runtime: runtime);
    });

    test('sendFilesToDeviceBatch ensures runtime and delegates', () async {
      final files = [sampleFile()];
      final device = sampleDevice();

      await service.sendFilesToDeviceBatch(files, device);

      expect(runtime.ensureReadyCalls, 1);
      expect(runtime.deviceBatchCalls, 1);
      expect(runtime.lastDeviceFiles, files);
      expect(runtime.lastDevice, device);
    });

    test('sendFilesToFriendBatch ensures runtime and delegates', () async {
      final files = [sampleFile()];
      final friend = sampleFriend();

      await service.sendFilesToFriendBatch(files, friend);

      expect(runtime.ensureReadyCalls, 1);
      expect(runtime.friendBatchCalls, 1);
      expect(runtime.lastFriendFiles, files);
      expect(runtime.lastFriend, friend);
    });

    test('legacy runtime cannot silently use a friend-wide targeted send',
        () async {
      expect(service.supportsTargetedFriendSend, false);
      await expectLater(
          Future.sync(() => service.sendFilesToFriendDeviceBatch(
                [sampleFile()],
                sampleFriend(),
                recipientDeviceId: 'selected-device',
              )),
          throwsStateError);
      expect(runtime.ensureReadyCalls, 0);
      expect(runtime.friendBatchCalls, 0);
    });
  });
}

class _FakeRemoteSendRuntime implements RemoteSendRuntime {
  int ensureReadyCalls = 0;
  int deviceBatchCalls = 0;
  int friendBatchCalls = 0;
  DeviceModel? lastDevice;
  Friend? lastFriend;
  List<ShareableFile>? lastDeviceFiles;
  List<ShareableFile>? lastFriendFiles;

  @override
  void ensureReady() {
    ensureReadyCalls += 1;
  }

  @override
  Future<void> sendFilesToDeviceBatch(
    List<ShareableFile> files,
    DeviceModel device,
  ) async {
    deviceBatchCalls += 1;
    lastDeviceFiles = files;
    lastDevice = device;
  }

  @override
  Future<void> sendFilesToFriendBatch(
    List<ShareableFile> files,
    Friend friend,
  ) async {
    friendBatchCalls += 1;
    lastFriendFiles = files;
    lastFriend = friend;
  }

  @override
  Future<void> cancelTransfer(String transferId) async {}
}
