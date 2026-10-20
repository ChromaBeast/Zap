part of 'direct_transfer_service_test.dart';

void _warmLifetimeTests(
  DirectTransferService Function() getService,
  _FakeDirectTransferWebRTCClient Function() getClient,
) {
  test('an active reused connection outlives its former idle deadline', () {
    fakeAsync((async) {
      final target = _target();
      final connection = _connection(
        sessionId: 'warm-session',
        sameLocalNetwork: true,
        allowPrivateHostCandidates: true,
        effectivePreference: WebRTCTransportPreference.preferDirect,
        connectionProfile: WebRTCConnectionProfile.lanOptimized,
      );
      getService().retainConnection(
          target: target,
          connection: connection,
          idleWindow: const Duration(seconds: 5));
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 4));
      DirectTransferConnection? reused;
      getService()
          .connectToTarget(target: target, onStatus: (_, {detail}) {})
          .then((value) => reused = value);
      async.flushMicrotasks();
      expect(reused, same(connection));
      expect(getService().hasReusableWarmConnection(target), isFalse);
      async.elapse(const Duration(minutes: 2));
      expect(getClient().closeCalls, hasLength(1));
      getService().retainConnection(
          target: target,
          connection: connection,
          idleWindow: const Duration(seconds: 5));
      async.flushMicrotasks();
      async.elapse(const Duration(seconds: 5));
      expect(getClient().closeCalls.last.reason, 'warm_session_expired');
    });
  });
  test('expires retained warm connections after the idle window', () {
    fakeAsync((async) {
      final target = _target();
      final connection = _connection(
        sessionId: 'warm-session',
        sameLocalNetwork: true,
        allowPrivateHostCandidates: true,
        effectivePreference: WebRTCTransportPreference.preferDirect,
        connectionProfile: WebRTCConnectionProfile.lanOptimized,
      );
      getService().retainConnection(
        target: target,
        connection: connection,
        idleWindow: const Duration(seconds: 5),
      );
      expect(getClient().closeCalls, hasLength(1));
      expect(getClient().closeCalls.single.keepWarm, isTrue);
      async.elapse(const Duration(seconds: 5));
      expect(getClient().closeCalls, hasLength(2));
      expect(getClient().closeCalls.last.reason, 'warm_session_expired');
      expect(getClient().closeCalls.last.keepWarm, isFalse);
    });
  });
  test('retains the default warm connection window longer than the old cutoff',
      () {
    fakeAsync((async) {
      final target = _target();
      final connection = _connection(
        sessionId: 'warm-session',
        sameLocalNetwork: true,
        allowPrivateHostCandidates: true,
        effectivePreference: WebRTCTransportPreference.preferDirect,
        connectionProfile: WebRTCConnectionProfile.lanOptimized,
      );
      getService().retainConnection(
        target: target,
        connection: connection,
      );
      expect(getClient().closeCalls, hasLength(1));
      expect(getClient().closeCalls.single.keepWarm, isTrue);
      async.elapse(const Duration(seconds: 16));
      expect(getClient().closeCalls, hasLength(1));
      async.elapse(const Duration(seconds: 44));
      expect(getClient().closeCalls, hasLength(2));
      expect(getClient().closeCalls.last.reason, 'warm_session_expired');
      expect(getClient().closeCalls.last.keepWarm, isFalse);
    });
  });
}
