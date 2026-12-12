import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import '../../../../support/smart_transfer_test_support.dart';

void main() {
  group('SmartTransferCoordinator', () {
    late FakeAuthGateway auth;
    late FakeDeviceGateway device;
    late FakeLocalGateway local;
    late FakeRemoteGateway remote;
    late SmartTransferCoordinator coordinator;

    setUp(() {
      auth = FakeAuthGateway();
      device = FakeDeviceGateway();
      local = FakeLocalGateway();
      remote = FakeRemoteGateway();
      coordinator = SmartTransferCoordinator(
        authService: auth,
        deviceService: device,
        localNearbyService: local,
        remoteSendWorkflow: remote,
      );
    });

    test('Local never falls back to remote after LAN failure', () async {
      auth.currentUserId = 'me';
      local.devicePeer = samplePeer(uid: 'me', deviceId: 'device-2');
      local.sendSucceeds = false;
      await expectLater(
          coordinator.sendToDevice(sampleDevice(), [sampleFile()],
              mode: TransferSendMode.local),
          throwsStateError);
      expect(remote.deviceBatchCalls, 0);
    });

    test('Remote skips discovery and local transfer', () async {
      auth.currentUserId = 'me';
      local.devicePeer = samplePeer(uid: 'me', deviceId: 'device-2');
      expect(
          await coordinator.sendToDevice(sampleDevice(), [sampleFile()],
              mode: TransferSendMode.remote),
          SmartTransferLane.remote);
      expect(local.sentPeers, isEmpty);
      expect(local.startWatchingCalls, 0);
      expect(device.refreshCalls, 0);
      expect(remote.deviceBatchCalls, 1);
    });

    test('Remote refuses nearby-only peers', () async {
      auth.currentUserId = 'me';
      await expectLater(
          coordinator.sendToNearbyPeer(
              samplePeer(uid: 'friend-1', deviceId: 'peer'), [sampleFile()],
              mode: TransferSendMode.remote),
          throwsStateError);
      expect(local.sentPeers, isEmpty);
    });

    test('Local refuses friend without local reachability', () async {
      auth.currentUserId = 'me';
      await expectLater(
          coordinator.sendToFriend(sampleFriend(), [sampleFile()],
              mode: TransferSendMode.local),
          throwsStateError);
      expect(remote.friendBatchCalls, 0);
    });

    test('starts local discovery on init', () async {
      coordinator.onInit();

      expect(local.startWatchingCalls, 1);
      expect(local.startOwnPresenceCalls, 1);
    });

    test('uses local lane for own device when local peer is available',
        () async {
      auth.currentUserId = 'me';
      local.devicePeer = samplePeer(uid: 'me', deviceId: 'device-2');

      final lane =
          await coordinator.sendToDevice(sampleDevice(), [sampleFile()]);

      expect(lane, SmartTransferLane.local);
      expect(device.refreshCalls, 1);
      expect(local.sentPeers.single.deviceId, 'device-2');
      expect(remote.deviceBatchCalls, 0);
    });

    test('falls back to remote device lane when local send fails', () async {
      auth.currentUserId = 'me';
      local.devicePeer = samplePeer(uid: 'me', deviceId: 'device-2');
      local.sendSucceeds = false;

      final lane =
          await coordinator.sendToDevice(sampleDevice(), [sampleFile()]);

      expect(lane, SmartTransferLane.remote);
      expect(remote.deviceBatchCalls, 1);
    });

    test('uses local lane for friend when local peer is available', () async {
      auth.currentUserId = 'me';
      local.userPeer = samplePeer(uid: 'friend-1', deviceId: 'friend-device');

      final lane =
          await coordinator.sendToFriend(sampleFriend(), [sampleFile()]);

      expect(lane, SmartTransferLane.local);
      expect(remote.friendBatchCalls, 0);
    });

    test('uses local-only lane for nearby peers', () async {
      auth.currentUserId = 'me';
      final peer = samplePeer(uid: 'nearby-user', deviceId: 'nearby-device');

      final lane = await coordinator.sendToNearbyPeer(peer, [sampleFile()]);

      expect(lane, SmartTransferLane.local);
      expect(local.sentPeers.single, peer);
      expect(remote.deviceBatchCalls, 0);
      expect(remote.friendBatchCalls, 0);
    });
  });
}
