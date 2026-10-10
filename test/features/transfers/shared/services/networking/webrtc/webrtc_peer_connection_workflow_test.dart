import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'peer_test_support.dart';
import '../../../../../../shared/get_storage_test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late PeerHarness harness;
  setUp(() async {
    await initTestStorage('peer_connection_workflow');
    await GetStorage.init();
    harness = PeerHarness();
  });
  tearDown(() => harness.dispose());

  test('setup creates ordered channel and an offer; open connection is reused',
      () async {
    final peer = await harness.connect();
    expect(peer.channelInit!.ordered, isTrue);
    expect(peer.channelInit!.negotiated, isFalse);
    expect(peer.descriptions.single.type, 'offer');
    expect(harness.configurations.single['iceTransportPolicy'], 'all');
    peer.channel.open();
    expect(
        harness.manager.canReuseTransferSession(
            transferSessionId: 'session', targetDeviceId: 'remote-device'),
        isTrue);
    await harness.connect();
    expect(harness.peers, hasLength(1));
    await harness.manager.waitUntilConnected(transferSessionId: 'session');
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('wait_open_skipped_already_open'));
    await harness.manager
        .closeTransferSession(transferSessionId: 'session', reason: 'done');
    expect(peer.closeCalls, 1);
    expect(peer.channel.closeCalls, 1);
    expect(harness.manager.hasActiveTransfers, isFalse);
  });

  test('open event completes a waiting connection immediately', () async {
    final peer = await harness.connect();
    final wait =
        harness.manager.waitUntilConnected(transferSessionId: 'session');
    peer.channel.open();
    await wait;
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('wait_open_completed'));
  });

  test('a closed session aborts its pending wait', () async {
    await harness.connect();
    final wait =
        harness.manager.waitUntilConnected(transferSessionId: 'session');
    final assertion = expectLater(wait, throwsStateError);
    await harness.manager.closeTransferSession(
        transferSessionId: 'session', reason: 'cancelled');
    await assertion;
  });

  test('terminal native state fails promptly rather than waiting for timeout',
      () async {
    final peer = await harness.connect();
    final wait =
        harness.manager.waitUntilConnected(transferSessionId: 'session');
    final assertion = expectLater(wait, throwsA(isA<TimeoutException>()));
    peer.connectionState = RTCPeerConnectionState.RTCPeerConnectionStateFailed;
    await assertion;
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('wait_open_failed_state'));
  });

  test('timeout is reported and leaves a diagnostic event', () async {
    await harness.connect();
    await expectLater(
      harness.manager
          .waitUntilConnected(transferSessionId: 'session', timeoutSeconds: 0),
      throwsA(isA<TimeoutException>()),
    );
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('wait_open_timed_out'));
  });

  test('prepared peer is reused and redundant warmup is deduplicated',
      () async {
    await harness.manager.prewarmConnectionResources();
    await harness.manager.prewarmConnectionResources();
    expect(harness.peers, hasLength(1));
    await harness.connect();
    expect(harness.peers, hasLength(1));
    await harness.manager.prewarmConnectionResources(force: true);
    expect(harness.peers, hasLength(1));
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('connection_artifacts_warm_skipped_active_session'));
  });

  test('support probe closes native resources and caches success', () async {
    expect(await harness.manager.verifyPeerConnectionSupport(), isTrue);
    expect(await harness.manager.verifyPeerConnectionSupport(), isTrue);
    expect(harness.peers, hasLength(1));
    expect(harness.peers.single.closeCalls, 1);
  });

  test('native plugin failure caches unsupported status and reports warmup',
      () async {
    harness.dispose();
    harness = PeerHarness(failCreation: true);
    expect(await harness.manager.verifyPeerConnectionSupport(), isFalse);
    await harness.manager.prewarmConnectionResources();
    expect(harness.manager.debugEvents.map((e) => e.stage),
        contains('connection_artifacts_warm_failed'));
  });
}
