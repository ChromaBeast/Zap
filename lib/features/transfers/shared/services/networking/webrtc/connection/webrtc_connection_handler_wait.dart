part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerWait on WebRTCManager {
  /// How long ICE may sit in `checking` before we force a relay-only restart.
  static const Duration _stalledIceWatchdogDelay = Duration(milliseconds: 2500);

  /// Cadence for the fallback poller.
  static const Duration _statePollInterval = Duration(milliseconds: 250);

  Future<void> waitUntilConnected({
    int timeoutSeconds = 30,
    String? transferSessionId,
  }) async {
    final waitStopwatch = Stopwatch()..start();
    WebRTCTransferSession? sessionForWait() {
      if (transferSessionId == null) return _session;
      return _sessionStore.sessionFor(transferSessionId);
    }

    String sessionConnectionState(WebRTCTransferSession? s) =>
        s?.connectionState ?? connectionState.value;
    String sessionIceConnectionState(WebRTCTransferSession? s) =>
        s?.iceConnectionState ?? iceConnectionState.value;
    String sessionDataChannelState(WebRTCTransferSession? s) =>
        s?.dataChannelState ?? dataChannelState.value;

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
    final listenerSession = initialSession;
    void Function()? openListener;

    void detachWait() {
      pollTimer?.cancel();
      timeoutTimer?.cancel();
      stalledIceWatchdog?.cancel();
      final listener = openListener;
      openListener = null;
      if (listener != null) {
        listenerSession?.dataChannelOpenListeners.remove(listener);
      }
      waitStopwatch.stop();
    }

    void tryCompleteOnOpen(WebRTCTransferSession? session) {
      if (session?.dataChannel?.state != RTCDataChannelState.RTCDataChannelOpen) {
        return;
      }
      detachWait();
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
      _reportConnectTiming(
          transferSessionId, ConnectionTimingOutcome.success);
    }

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

    stalledIceWatchdog = Timer(_stalledIceWatchdogDelay, () {
      if (completer.isCompleted || stalledIceRestartFired) return;
      final session = sessionForWait();
      final iceState = session?.peerConnection?.iceConnectionState;
      final isStillChecking =
          iceState == RTCIceConnectionState.RTCIceConnectionStateChecking;
      final hasTurn = !(_turnCredentialsService
              ?.cachedCredentialsExpireWithin(const Duration(hours: 1)) ??
          true);
      if (isStillChecking && hasTurn && !stalledIceRestartFired) {
        stalledIceRestartFired = true;
        _logTransferState('ice_stalled_watchdog_triggered', data: {
          'iceState': iceState.toString(),
          'hasTurnCredentials': hasTurn,
          'watchdogMs': _stalledIceWatchdogDelay.inMilliseconds,
        });
        Zap.log(
            'WebRTC: ICE stalled after ${_stalledIceWatchdogDelay.inMilliseconds}ms — triggering relay-only restart');
        unawaited(_restartIce(forceRelay: true).catchError((e) {
          Zap.log('WebRTC: Stalled-ICE relay restart failed: $e');
        }));
      }
    });

    tryCompleteOnOpen(initialSession);
    if (completer.isCompleted) return completer.future;

    openListener = () => tryCompleteOnOpen(sessionForWait());
    listenerSession?.dataChannelOpenListeners.add(openListener!);

    pollTimer = Timer.periodic(_statePollInterval, (_) {
      final session = sessionForWait();
      if (transferSessionId != null &&
          session != null &&
          _sessionCancelMatches(session)) {
        detachWait();
        if (!completer.isCompleted) {
          completer.completeError(WebRTCTransferCancelledException(
              _cancelFinalizationFor(session)));
        }
        return;
      }
      if (transferSessionId != null && session == null) {
        detachWait();
        if (!completer.isCompleted) {
          completer.completeError(
              StateError('Transfer session $transferSessionId was closed.'));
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
      final isTerminalFailure = peerState ==
              RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateClosed ||
          peerStateText.contains('Failed') ||
          peerStateText.contains('Closed') ||
          iceStateText.contains('Failed') ||
          iceStateText.contains('Closed');
      if (isTerminalFailure) {
        detachWait();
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
          forceInvalidateTurnCredentials();
          _reportConnectTiming(
              transferSessionId, ConnectionTimingOutcome.failed);
          completer.completeError(TimeoutException(
              'WebRTC connection failed (direct and relay paths failed).'));
        }
      }
    });

    timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      detachWait();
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
        forceInvalidateTurnCredentials();
        _reportConnectTiming(
            transferSessionId, ConnectionTimingOutcome.timeout);
        completer.completeError(TimeoutException(
            'WebRTC connection timed out after ${timeoutSeconds}s (peer unreachable).'));
      }
    });

    return completer.future;
  }
}
