import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import 'peer_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PeerHarness harness;
  setUp(() async {
    await initTestStorage('signaled_peer_workflow');
    await GetStorage.init();
    harness = PeerHarness();
    await harness.manager.init('local-device');
  });
  tearDown(() => harness.dispose());

  void signal(String type,
      {String session = 'session', Map<String, dynamic> extra = const {}}) {
    harness.db.signalingRef('me', 'local-device').emitChild({
      'type': type,
      'senderId': 'me',
      'senderDeviceId': 'remote-device',
      'transferId': session,
      'ts': DateTime.now().millisecondsSinceEpoch,
      ...extra,
    });
  }

  Future<void> waitFor(String stage) async {
    for (var i = 0; i < 200; i++) {
      if (harness.manager.debugEvents.any((event) => event.stage == stage)) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 10));
    }
    fail('Missing $stage: ${harness.logs.lines.join('\n')}');
  }

  void validSession(
      {String recipient = 'me',
      String device = 'local-device',
      String senderDevice = 'remote-device',
      int? expires}) {
    harness.db.ref('transfer_sessions/me/session').set({
      'recipientUid': recipient,
      'recipientDeviceId': device,
      'senderDeviceId': senderDevice,
      'authorizationMode': 'self',
      'expiresAt': expires ??
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch,
    });
  }

  test(
      'outgoing offer is signaled and queued candidates flush when answer arrives',
      () async {
    final peer = await harness.connect();
    expect(harness.db.signalingRef('me', 'remote-device').writes.single,
        containsPair('type', 'offer'));
    signal('candidate', extra: {
      'candidate': 'candidate:1 1 udp 1 10.1.1.1 99 typ host',
      'sdpMid': '0',
      'sdpMLineIndex': 0
    });
    await waitFor('candidate_queued_no_remote_description');
    signal('answer', extra: {'sdp': 'remote-answer', 'sdpType': 'answer'});
    await waitFor('candidate_flushed');
    expect(peer.candidates.single.candidate, contains('10.1.1.1'));
    expect(peer.remoteDescription!.type, 'answer');
    signal('answer', extra: {'sdp': 'remote-answer', 'sdpType': 'answer'});
    await waitFor('answer_ignored_duplicate');
    expect(peer.descriptions.where((d) => d.type == 'answer'), hasLength(1));
    peer.onIceCandidate!(
        RTCIceCandidate('candidate:2 1 udp 1 10.1.1.2 99 typ host', '0', 0));
    await waitFor('local_candidate_generated');
  });

  test('validated incoming offer creates negotiated channel and sends answer',
      () async {
    validSession();
    signal('offer', extra: {
      'sdp': 'incoming-offer',
      'sdpType': 'offer',
      'supportsNegotiatedDc': true
    });
    await waitFor('answer_sent');
    final peer = harness.peers.single;
    expect(peer.channelInit!.negotiated, isTrue);
    expect(peer.channelInit!.id, 0);
    expect(peer.descriptions.map((d) => d.type), ['offer', 'answer']);
    expect(harness.db.signalingRef('me', 'remote-device').writes.single,
        containsPair('type', 'answer'));
    signal('offer', extra: {'sdp': 'incoming-offer', 'sdpType': 'offer'});
    await waitFor('offer_ignored_duplicate');
    expect(harness.peers, hasLength(1));
  });

  test(
      'legacy incoming offer attaches in-band channel and buffers request for UI',
      () async {
    validSession();
    signal('offer', extra: {'sdp': 'legacy-offer', 'sdpType': 'offer'});
    await waitFor('answer_sent');
    final peer = harness.peers.single;
    peer.onDataChannel!(peer.channel);
    peer.channel.open();
    peer.channel.receive(
        {'type': 'metadata', 'id': 'file', 'name': '../safe.txt', 'size': 3});
    await waitFor('receive_request_buffered');
    final files = <String>[];
    harness.manager.addIncomingFileRequestHandler((request) {
      files.add(request.fileName);
      return true;
    });
    expect(files.single, isNot(contains('/')));
    harness.manager.rejectIncomingTransfer(transferSessionId: 'session');
    expect(peer.channel.sent.last.text, contains('reject'));
  });

  for (final negotiated in [false, true]) {
    test(
        'ICE restart preserves the open ${negotiated ? 'negotiated' : 'in-band'} channel',
        () async {
      validSession();
      signal('offer', extra: {
        'sdp': 'initial-offer',
        'sdpType': 'offer',
        'supportsNegotiatedDc': negotiated
      });
      await waitFor('answer_sent');
      final peer = harness.peers.single;
      if (!negotiated) peer.onDataChannel!(peer.channel);
      peer.channel.open();
      final callback = peer.channel.onMessage;
      final answerCount =
          peer.descriptions.where((d) => d.type == 'answer').length;
      signal('offer', extra: {
        'sdp': 'restart-offer',
        'sdpType': 'offer',
        'supportsNegotiatedDc': negotiated
      });
      for (var i = 0;
          i < 200 &&
              peer.descriptions.where((d) => d.type == 'answer').length ==
                  answerCount;
          i++) {
        await Future<void>.delayed(const Duration(milliseconds: 10));
      }
      expect(peer.remoteDescription!.sdp, 'restart-offer');
      expect(peer.descriptions.where((d) => d.type == 'answer').length,
          answerCount + 1);
      expect(harness.peers, hasLength(1));
      expect(peer.closeCalls, 0);
      expect(peer.channel.closeCalls, 0);
      expect(peer.channel.state, RTCDataChannelState.RTCDataChannelOpen);
      expect(peer.channel.onMessage, same(callback));
    });
  }

  test('an open channel ignores a restart from another device', () async {
    validSession();
    signal('offer', extra: {
      'sdp': 'initial-offer',
      'sdpType': 'offer',
      'supportsNegotiatedDc': true
    });
    await waitFor('answer_sent');
    final peer = harness.peers.single;
    peer.channel.open();
    signal('offer', extra: {
      'sdp': 'spoofed-offer',
      'sdpType': 'offer',
      'senderDeviceId': 'another-device'
    });
    await waitFor('offer_ignored_peer_mismatch');
    expect(peer.remoteDescription!.sdp, 'initial-offer');
    expect(peer.channel.closeCalls, 0);
    expect(peer.closeCalls, 0);
  });

  test('an invalid restart cannot reset the active data channel', () async {
    validSession();
    signal('offer', extra: {
      'sdp': 'initial-offer',
      'sdpType': 'offer',
      'supportsNegotiatedDc': true
    });
    await waitFor('answer_sent');
    final peer = harness.peers.single;
    peer.channel.open();
    validSession(recipient: 'another-user');
    signal('offer', extra: {'sdp': 'invalid-restart', 'sdpType': 'offer'});
    await waitFor('offer_rejected_invalid_session');
    await flushPeerCallbacks();
    expect(peer.remoteDescription!.sdp, 'initial-offer');
    expect(peer.descriptions.where((d) => d.type == 'answer'), hasLength(1));
    expect(peer.channel.closeCalls, 0);
    expect(peer.closeCalls, 0);
  });

  for (final invalid in ['recipient', 'device', 'sender', 'expired']) {
    test('invalid $invalid session cannot send an answer', () async {
      validSession(
          recipient: invalid == 'recipient' ? 'another-user' : 'me',
          device: invalid == 'device' ? 'another-device' : 'local-device',
          senderDevice: invalid == 'sender' ? 'wrong-sender' : 'remote-device',
          expires: invalid == 'expired' ? 1 : null);
      signal('offer', extra: {'sdp': 'invalid-offer', 'sdpType': 'offer'});
      await waitFor('offer_rejected_invalid_session');
      expect(harness.db.signalingRef('me', 'remote-device').writes, isEmpty);
      await flushPeerCallbacks();
      // An unvalidated sender never reaches offer handling, so it can
      // neither answer nor displace a session already in progress.
      final stages = harness.manager.debugEvents.map((e) => e.stage);
      expect(stages, isNot(contains('offer_handling_started')));
      expect(stages, isNot(contains('answer_sent')));
    });
  }
}
