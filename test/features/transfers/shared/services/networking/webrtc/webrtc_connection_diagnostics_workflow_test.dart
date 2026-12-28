import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/turn/turn_credentials_service.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import 'peer_test_support.dart';
import 'webrtc_manager_test_fakes.dart';

class _AvailableTurn extends FakeTurnCredentialsService {
  @override
  Future<TurnCredentials?> getCredentials(
          {bool force = false,
          Duration ttl = TurnCredentialsService.defaultTtl,
          Duration refreshWindow = TurnCredentials.expirySkew}) async =>
      TurnCredentials(
          username: 'test-user',
          credential: 'test-only',
          expiresAt: DateTime.now().add(const Duration(hours: 2)),
          urls: ['turn:relay.example.test:3478']);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PeerHarness harness;
  setUp(() async {
    await initTestStorage('connection_diagnostics');
    await GetStorage.init();
    harness = PeerHarness(turnCredentialsService: _AvailableTurn());
  });
  tearDown(() => harness.dispose());

  for (final candidate in ['host', 'srflx', 'relay']) {
    test(
        'selected $candidate candidate classifies the route and deduplicates logs',
        () async {
      final peer = await harness.connect();
      peer.reports = [
        StatsReport(
            'transport', 'transport', 0, {'selectedCandidatePairId': 'pair'}),
        StatsReport('pair', 'candidate-pair', 0, {
          'localCandidateId': 'local',
          'remoteCandidateId': 'remote',
          'state': 'succeeded',
          'selected': true
        }),
        StatsReport('local', 'local-candidate', 0, {
          'candidateType': candidate,
          'address': '192.168.1.2',
          'protocol': 'udp',
          'port': 12
        }),
        StatsReport('remote', 'remote-candidate', 0, {
          'candidateType': candidate,
          'address': '10.0.0.3',
          'protocol': 'udp',
          'port': 34
        }),
      ];
      peer.onConnectionState!(
          RTCPeerConnectionState.RTCPeerConnectionStateConnected);
      await flushPeerCallbacks();
      final expected = candidate == 'host'
          ? WebRTCConnectionRoute.localNetwork
          : candidate == 'relay'
              ? WebRTCConnectionRoute.relayed
              : WebRTCConnectionRoute.directInternet;
      expect(harness.manager.currentConnectionRoute, expected);
      peer.onConnectionState!(
          RTCPeerConnectionState.RTCPeerConnectionStateConnected);
      await flushPeerCallbacks();
      expect(
          harness.manager.debugEvents
              .where((e) => e.stage == 'selected_candidate_pair'),
          hasLength(1));
      expect(harness.manager.turnDiagnostics.value,
          contains('route=${expected.label}'));
    });
  }

  for (final (remote, expected) in [
    ('2001:db8:1:2::9', WebRTCConnectionRoute.localNetwork),
    ('2001:db8:1:3::9', WebRTCConnectionRoute.directInternet),
  ]) {
    test('a peer at $remote is ${expected.name}', () async {
      final peer = await harness.connect();
      peer.reports = [
        StatsReport('pair', 'candidate-pair', 0, {
          'localCandidateId': 'local',
          'remoteCandidateId': 'remote',
          'state': 'succeeded',
          'selected': true,
        }),
        StatsReport('local', 'local-candidate', 0,
            {'candidateType': 'host', 'address': '2001:db8:1:2::5'}),
        StatsReport('remote', 'remote-candidate', 0,
            {'candidateType': 'prflx', 'address': remote}),
      ];
      peer.onConnectionState!(
          RTCPeerConnectionState.RTCPeerConnectionStateConnected);
      await flushPeerCallbacks();
      expect(harness.manager.currentConnectionRoute, expected);
    });
  }

  test('missing selected pair emits diagnostic while gathering state updates',
      () async {
    final peer = await harness.connect();
    peer.reports = [StatsReport('audio', 'inbound-rtp', 0, {})];
    peer.onIceGatheringState!(
        RTCIceGatheringState.RTCIceGatheringStateComplete);
    peer.onIceConnectionState!(
        RTCIceConnectionState.RTCIceConnectionStateConnected);
    await flushPeerCallbacks();
    expect(harness.manager.iceGatheringState.value, contains('Complete'));
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('selected_candidate_pair_unavailable'));
  });

  test('network recovery requests ICE restart without replacing connection',
      () async {
    final peer = await harness.connect();
    peer.iceConnectionState =
        RTCIceConnectionState.RTCIceConnectionStateDisconnected;
    await harness.manager.handleNetworkChange();
    expect(peer.offers.last, {'iceRestart': true});
    expect(harness.peers, hasLength(1));
  });

  test(
      'mid-transfer failure escalates to relay and stale callbacks stay harmless',
      () async {
    final peer = await harness.connect();
    peer.channel.open();
    final oldCallback = peer.onConnectionState!;
    oldCallback(RTCPeerConnectionState.RTCPeerConnectionStateFailed);
    await flushPeerCallbacks();
    expect(peer.configuration, isNotNull,
        reason: harness.logs.lines.join('\n'));
    expect(peer.configuration!['iceTransportPolicy'], 'relay');
    expect(peer.offers.last, {'iceRestart': true});
    await harness.manager
        .closeTransferSession(transferSessionId: 'session', reason: 'done');
    oldCallback(RTCPeerConnectionState.RTCPeerConnectionStateConnected);
    expect(harness.manager.hasActiveTransfers, isFalse);
  });
}
