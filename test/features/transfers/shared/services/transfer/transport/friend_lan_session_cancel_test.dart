import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/friend_lan_transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';

import '../../../../../../support/smart_transfer_test_support.dart';
import 'recipient_device_preservation_fakes.dart';

void main() {
  final peer = samplePeer(uid: 'friend-1', deviceId: 'selected');
  final target = AutoTransferTarget.nearbyPeer(peer, friend: sampleFriend());
  final job = AutoTransferJob(target: target, files: [sampleFile()]);

  Future<RecipientSessions> sendWith(NearbySendStatus status) async {
    final nearby = RecipientNearbyService()
      ..sendResult = NearbySendResult(status);
    final sessions = RecipientSessions();
    final transport = FriendLanTransferTransport(
        nearby: nearby, sessions: sessions, devices: FakeDeviceGateway());
    final probe = await transport.probe(target);
    await transport.send(job, probeResult: probe);
    await pumpEventQueue();
    return sessions;
  }

  test('an attempt that sent nothing cancels its unused session', () async {
    final sessions = await sendWith(NearbySendStatus.safeFailure);
    expect(sessions.cancelled, ['friend-session']);
  });

  test('a started transfer keeps its session', () async {
    final sessions = await sendWith(NearbySendStatus.started);
    expect(sessions.cancelled, isEmpty);
  });

  test('a terminal failure keeps its session', () async {
    // The recipient may already hold the session, so it must not be pulled.
    final sessions = await sendWith(NearbySendStatus.partialFailure);
    expect(sessions.cancelled, isEmpty);
  });
}
