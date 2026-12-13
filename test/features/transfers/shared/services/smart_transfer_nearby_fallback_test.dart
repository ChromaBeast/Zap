import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_coordinator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/connection_preferences.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';

import '../../../../support/smart_transfer_test_support.dart';
import '../../../../shared/get_storage_test_support.dart';
import 'transfer/transport/recipient_device_preservation_fakes.dart';

void main() {
  late FakeAuthGateway auth;
  late FakeDeviceGateway devices;
  late FakeLocalGateway local;
  late FakeRemoteGateway remote;
  late SmartTransferCoordinator coordinator;
  late List<Friend> friends;

  setUp(() {
    auth = FakeAuthGateway()..currentUserId = 'me';
    devices = FakeDeviceGateway()..myDevicesList = [sampleDevice()];
    local = FakeLocalGateway()..sendSucceeds = false;
    remote = TargetedRemoteGateway();
    friends = [sampleFriend()];
    coordinator = SmartTransferCoordinator(
      authService: auth,
      deviceService: devices,
      localNearbyService: local,
      remoteSendWorkflow: remote,
      friendsProvider: () => friends,
    );
  });

  test('Auto nearby own-device failure falls back to remote', () async {
    final lane = await coordinator.sendToNearbyPeer(
      samplePeer(uid: 'me', deviceId: 'device-2'),
      [sampleFile()],
    );
    expect(lane, SmartTransferLane.remote);
    expect(local.sentPeers, hasLength(1));
    expect(remote.deviceBatchCalls, 1);
  });

  test('Auto nearby friend failure falls back to trusted friend workflow',
      () async {
    final lane = await coordinator.sendToNearbyPeer(
      samplePeer(uid: 'friend-1', deviceId: 'friend-device'),
      [sampleFile()],
    );
    expect(lane, SmartTransferLane.remote);
    expect((remote as TargetedRemoteGateway).targetedSends,
        [('friend-1', 'friend-device', false)]);
    expect(remote.friendBatchCalls, 0);
    expect(remote.deviceBatchCalls, 0);
  });

  test('Local mode never enables remote fallback for a known nearby device',
      () async {
    await expectLater(
        coordinator.sendToNearbyPeer(
          samplePeer(uid: 'me', deviceId: 'device-2'),
          [sampleFile()],
          mode: TransferSendMode.local,
        ),
        throwsStateError);
    expect(remote.deviceBatchCalls, 0);
  });

  test('unknown nearby identity cannot acquire remote fallback', () async {
    await expectLater(
        coordinator.sendToNearbyPeer(
          samplePeer(uid: 'stranger', deviceId: 'device-2'),
          [sampleFile()],
        ),
        throwsStateError);
    expect(remote.deviceBatchCalls + remote.friendBatchCalls, 0);
  });

  test('a stale friendship from another account cannot enable fallback',
      () async {
    auth.currentUserId = 'another-account';
    await expectLater(
        coordinator.sendToNearbyPeer(
          samplePeer(uid: 'friend-1', deviceId: 'friend-device'),
          [sampleFile()],
        ),
        throwsStateError);
    expect(remote.friendBatchCalls, 0);
  });

  test('a ready nearby connection stays local instead of falling back',
      () async {
    local.sendSucceeds = true;
    final lane = await coordinator.sendToNearbyPeer(
      samplePeer(uid: 'me', deviceId: 'device-2'),
      [sampleFile()],
    );
    expect(lane, SmartTransferLane.local);
    expect(remote.deviceBatchCalls, 0);
  });

  test('privacy relay preserves the selected friend device without local send',
      () async {
    final storage = await initTestStorage('recipient_privacy_relay');
    // Stored by older builds; read through the migration.
    await storage.write(
        ConnectionPreferences.legacyRoutingModeKey, 'privacy_relay');
    coordinator = SmartTransferCoordinator(
      authService: auth,
      deviceService: devices,
      localNearbyService: local,
      remoteSendWorkflow: remote,
      friendsProvider: () => friends,
      storage: storage,
    );
    for (final deviceId in ['friend-device', 'second-friend-device']) {
      expect(
          await coordinator.sendToNearbyPeer(
            samplePeer(uid: 'friend-1', deviceId: deviceId),
            [sampleFile()],
          ),
          SmartTransferLane.remote);
    }
    expect((remote as TargetedRemoteGateway).targetedSends, [
      ('friend-1', 'friend-device', true),
      ('friend-1', 'second-friend-device', true),
    ]);
    expect(local.sentPeers, isEmpty);
    expect(remote.friendBatchCalls + remote.deviceBatchCalls, 0);
  });

  test('privacy relay rejects a gateway that cannot target the friend device',
      () async {
    final storage = await initTestStorage('recipient_privacy_unsupported');
    await storage.write(ConnectionPreferences.privacyRelayKey, true);
    remote = FakeRemoteGateway();
    coordinator = SmartTransferCoordinator(
      authService: auth,
      deviceService: devices,
      localNearbyService: local,
      remoteSendWorkflow: remote,
      friendsProvider: () => friends,
      storage: storage,
    );
    await expectLater(
        coordinator.sendToNearbyPeer(
          samplePeer(uid: 'friend-1', deviceId: 'friend-device'),
          [sampleFile()],
        ),
        throwsStateError);
    expect(local.sentPeers, isEmpty);
    expect(remote.friendBatchCalls + remote.deviceBatchCalls, 0);
  });
}
