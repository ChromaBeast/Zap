import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/friend_lan_transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_remote.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/remote_send_workflow_service.dart';

import '../../../../../../support/smart_transfer_test_support.dart';
import 'recipient_device_preservation_fakes.dart';

void main() {
  final selected = samplePeer(uid: 'friend-1', deviceId: 'selected');
  final other = samplePeer(uid: 'friend-1', deviceId: 'other');
  final target =
      AutoTransferTarget.nearbyPeer(selected, friend: sampleFriend());
  AutoTransferJob job(AutoTransferTarget target) =>
      AutoTransferJob(target: target, files: [sampleFile()]);

  test('friend LAN sends to the selected device even with another user match',
      () async {
    final nearby = RecipientNearbyService()..userPeer = other;
    final sessions = RecipientSessions();
    final transport = FriendLanTransferTransport(
        nearby: nearby, sessions: sessions, devices: FakeDeviceGateway());
    final probe = await transport.probe(target);
    expect(probe.metadata, same(selected));
    expect(
        (await transport.send(job(target), probeResult: probe)).started, true);
    expect(nearby.userLookups, isEmpty);
    expect(nearby.sent, [selected]);
    expect(sessions.recipients, [('friend-1', 'selected')]);
  });

  test('native selected friend resolves only that device on friend LAN',
      () async {
    final native = LocalNearbyPeer(
      uid: selected.uid,
      deviceId: selected.deviceId,
      displayName: selected.displayName,
      publicKey: 'nearby-native',
      expiresAt: DateTime(2100),
      address: 'native-endpoint',
      port: 0,
      visibility: 'nearby',
    );
    final nativeTarget =
        AutoTransferTarget.nearbyPeer(native, friend: sampleFriend());
    final nearby = RecipientNearbyService()
      ..userPeer = other
      ..devicePeer = selected;
    final transport = FriendLanTransferTransport(
        nearby: nearby,
        sessions: RecipientSessions(),
        devices: FakeDeviceGateway());
    expect((await transport.probe(nativeTarget)).metadata, same(selected));
    expect(nearby.deviceLookups, [('friend-1', 'selected')]);
    expect(nearby.userLookups, isEmpty);
    nearby.devicePeer = other;
    expect((await transport.probe(nativeTarget)).available, false);
  });

  test('friend LAN rejects probe metadata for another friend device', () async {
    final nearby = RecipientNearbyService()..userPeer = other;
    final sessions = RecipientSessions();
    final transport = FriendLanTransferTransport(
        nearby: nearby, sessions: sessions, devices: FakeDeviceGateway());
    final wrongProbe =
        await transport.probe(AutoTransferTarget.friend(sampleFriend()));
    expect((await transport.send(job(target), probeResult: wrongProbe)).started,
        false);
    expect(sessions.recipients, isEmpty);
    expect(nearby.sent, isEmpty);
    expect(nearby.userLookups, ['friend-1']);
  });

  for (final status in [
    NearbySendStatus.cancelled,
    NearbySendStatus.rejected,
    NearbySendStatus.partialFailure,
  ]) {
    test('friend LAN $status stops fallback after a receiver decision',
        () async {
      final nearby = RecipientNearbyService()
        ..sendResult = NearbySendResult(status);
      final transport = FriendLanTransferTransport(
          nearby: nearby,
          sessions: RecipientSessions(),
          devices: FakeDeviceGateway());
      final probe = await transport.probe(target);
      final result = await transport.send(job(target), probeResult: probe);
      expect(result.terminalFailure, true);
      expect(result.started, false);
      expect(nearby.sent, [selected]);
    });
  }

  test('remote fallback preserves each selected friend device', () async {
    final gateway = TargetedRemoteGateway();
    final transport = RemoteSendTransferTransport(remoteGateway: gateway);
    for (final peer in [selected, other]) {
      final recipient =
          AutoTransferTarget.nearbyPeer(peer, friend: sampleFriend());
      expect((await transport.probe(recipient)).available, true);
      expect((await transport.send(job(recipient))).started, true);
    }
    expect(gateway.targetedSends,
        [('friend-1', 'selected', false), ('friend-1', 'other', false)]);
    expect(gateway.friendBatchCalls + gateway.deviceBatchCalls, 0);
    await transport.send(job(AutoTransferTarget.friend(sampleFriend())));
    expect(gateway.friendBatchCalls, 1);
  });

  test('unsupported targeted remote excludes the route and refuses direct send',
      () async {
    final gateway = FakeRemoteGateway();
    final transport = RemoteSendTransferTransport(remoteGateway: gateway);
    final probe = await transport.probe(target);
    expect(probe.available, false);
    expect(probe.failureReason, TransportFailureReason.unsupported);
    expect(probe.detail, contains('selected friend device'));
    await expectLater(transport.send(job(target)), throwsStateError);
    expect(gateway.friendBatchCalls + gateway.deviceBatchCalls, 0);
  });

  test('workflow passes the selected device and relay choice to its runtime',
      () async {
    final runtime = TargetedRemoteGateway();
    final service = RemoteSendWorkflowService(runtime: runtime);
    expect(service.supportsTargetedFriendSend, true);
    await service.sendFilesToFriendDeviceBatch([sampleFile()], sampleFriend(),
        recipientDeviceId: 'selected', forceRelay: true);
    expect(runtime.readyCalls, 1);
    expect(runtime.targetedSends, [('friend-1', 'selected', true)]);
    expect(runtime.friendBatchCalls, 0);
  });
}
