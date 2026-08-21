part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerWait on WebRTCManager {
  Future<void> waitUntilConnected({
    int timeoutSeconds = 30,
    String? transferSessionId,
  }) async {
    final waitStopwatch = Stopwatch()..start();
    WebRTCTransferSession? sessionForWait() {
      if (transferSessionId == null) {
        return _session;
      }
      return _sessionStore.sessionFor(transferSessionId);
    }

    String sessionConnectionState(WebRTCTransferSession? session) =>
        session?.connectionState ?? connectionState.value;

    String sessionIceConnectionState(WebRTCTransferSession? session) =>
        session?.iceConnectionState ?? iceConnectionState.value;

    String sessionDataChannelState(WebRTCTransferSession? session) =>
        session?.dataChannelState ?? dataChannelState.value;

    final initialSession = sessionForWait();
    if (transferSessionId != null) {
      _throwIfTransferCancelled(transferSessionId);
    }
    if (initialSession?.dataChannel?.state ==
        RTCDataChannelState.RTCDataChannelOpen) {
      _logTransferState('wait_open_skipped_already_open', data: {
        ...buildWebRTCPhaseTelemetry(
          phase: 'wait_open_skipped_already_open',
          elapsedMs: 0,
          timeoutSeconds: timeoutSeconds,
          peerState: sessionConnectionState(initialSession),
          iceState: sessionIceConnectionState(initialSession),
          dataChannelState: sessionDataChannelState(initialSession),
        ),
      });
      return;
    }

    final completer = Completer<void>();
    Timer? pollTimer;
    Timer? timeoutTimer;
    Timer? stalledIceWatchdog;
    bool stalledIceRestartFired = false;
    _logTransferState('wait_open_started', data: {
      ...buildWebRTCPhaseTelemetry(
        phase: 'wait_open_started',
        elapsedMs: 0,
        timeoutSeconds: timeoutSeconds,
        peerState: sessionConnectionState(initialSession),
        iceState: sessionIceConnectionState(initialSession),
        dataChannelState: sessionDataChannelState(initialSession),
      ),
    });

    stalledIceWatchdog = Timer(const Duration(milliseconds: 2500), () {
      if (completer.isCompleted || stalledIceRestartFired) return;
      final session = sessionForWait();
      final peerConnection = session?.peerConnection;
      final iceState = peerConnection?.iceConnectionState;
      final isStillChecking =
          iceState == RTCIceConnectionState.RTCIceConnectionStateChecking;
      final hasTurnCredentials = !(_turnCredentialsService
              ?.cachedCredentialsExpireWithin(const Duration(hours: 1)) ??
          true);
      if (isStillChecking && hasTurnCredentials && !stalledIceRestartFired) {
        stalledIceRestartFired = true;
        _logTransferState('ice_stalled_watchdog_triggered', data: {
          'iceState': iceState.toString(),
          'hasTurnCredentials': hasTurnCredentials,
        });
        Zap.log('WebRTC: ICE stalled after 4s — triggering relay-only restart');
        unawaited(_restartIce(forceRelay: true).catchError((e) {
          Zap.log('WebRTC: Stalled-ICE relay restart failed: $e');
        }));
      }
    });

    void tryCompleteOnOpen(WebRTCTransferSession? session) {
      if (session?.dataChannel?.state ==
          RTCDataChannelState.RTCDataChannelOpen) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        stalledIceWatchdog?.cancel();
        waitStopwatch.stop();
        _logTransferState('wait_open_completed', data: {
          ...buildWebRTCPhaseTelemetry(
            phase: 'wait_open_completed',
            elapsedMs: waitStopwatch.elapsedMilliseconds,
            timeoutSeconds: timeoutSeconds,
            peerState: sessionConnectionState(session),
            iceState: sessionIceConnectionState(session),
            dataChannelState: sessionDataChannelState(session),
          ),
        });
        if (!completer.isCompleted) completer.complete();
      }
    }

    tryCompleteOnOpen(initialSession);
    if (completer.isCompleted) return completer.future;

    pollTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      final session = sessionForWait();
      if (transferSessionId != null &&
          session != null &&
          _sessionCancelMatches(session)) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        stalledIceWatchdog?.cancel();
        waitStopwatch.stop();
        if (!completer.isCompleted) {
          completer.completeError(
            WebRTCTransferCancelledException(_cancelFinalizationFor(session)),
          );
        }
        return;
      }
      if (transferSessionId != null && session == null) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        stalledIceWatchdog?.cancel();
        waitStopwatch.stop();
        if (!completer.isCompleted) {
          completer.completeError(
            StateError('Transfer session $transferSessionId was closed.'),
          );
        }
        return;
      }

      if (session?.dataChannel?.state ==
          RTCDataChannelState.RTCDataChannelOpen) {
        tryCompleteOnOpen(session);
        return;
      }

      final peerConnection = session?.peerConnection;
      final peerState = peerConnection?.connectionState;
      final iceState = peerConnection?.iceConnectionState;
      final peerStateText = sessionConnectionState(session);
      final iceStateText = sessionIceConnectionState(session);
      if (peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateClosed ||
          peerStateText.contains('Failed') ||
          peerStateText.contains('Closed') ||
          iceStateText.contains('Failed') ||
          iceStateText.contains('Closed')) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        stalledIceWatchdog?.cancel();
        waitStopwatch.stop();
        _logTransferState('wait_open_failed_state', data: {
          ...buildWebRTCPhaseTelemetry(
            phase: 'wait_open_failed_state',
            elapsedMs: waitStopwatch.elapsedMilliseconds,
            timeoutSeconds: timeoutSeconds,
            peerState: peerState?.toString() ?? peerStateText,
            iceState: iceState?.toString() ?? iceStateText,
            dataChannelState: sessionDataChannelState(session),
          ),
        });
        if (!completer.isCompleted) {
          completer.completeError(TimeoutException(
              'WebRTC connection failed before data channel opened.'));
        }
      }
    });

    timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      pollTimer?.cancel();
      stalledIceWatchdog?.cancel();
      waitStopwatch.stop();
      _logTransferState('wait_open_timed_out', data: {
        ...buildWebRTCPhaseTelemetry(
          phase: 'wait_open_timed_out',
          elapsedMs: waitStopwatch.elapsedMilliseconds,
          timeoutSeconds: timeoutSeconds,
          peerState: sessionConnectionState(sessionForWait()),
          iceState: sessionIceConnectionState(sessionForWait()),
          dataChannelState: sessionDataChannelState(sessionForWait()),
        ),
      });
      if (!completer.isCompleted) {
        completer.completeError(
            TimeoutException('WebRTC connection timed out after ${timeoutSeconds}s'));
      }
    });

    return completer.future;
  }
}
