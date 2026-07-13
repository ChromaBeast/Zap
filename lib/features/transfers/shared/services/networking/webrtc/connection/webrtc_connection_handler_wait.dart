part of '../webrtc_manager.dart';

Map<String, dynamic> buildWebRTCPhaseTelemetry({
  required String phase,
  int? elapsedMs,
  int? timeoutSeconds,
  String? blockingSessionId,
  bool? contended,
  bool? cacheHit,
  int? cacheAgeMs,
  String? turnServerGroup,
  String? turnRegion,
  int? turnUrlCount,
  int? iceCandidatePoolSize,
  String? iceTransportPolicy,
  bool? forceRelay,
  bool? allowPrivateHostCandidates,
  String? connectionProfile,
  String? peerState,
  String? iceState,
  String? dataChannelState,
}) {
  return {
    'phase': phase,
    if (elapsedMs != null) 'elapsedMs': elapsedMs,
    if (timeoutSeconds != null) 'timeoutSeconds': timeoutSeconds,
    if (blockingSessionId != null) 'blockingSessionId': blockingSessionId,
    if (contended != null) 'contended': contended,
    if (cacheHit != null) 'cacheHit': cacheHit,
    if (cacheAgeMs != null) 'cacheAgeMs': cacheAgeMs,
    if (turnServerGroup != null) 'turnServerGroup': turnServerGroup,
    if (turnRegion != null) 'turnRegion': turnRegion,
    if (turnUrlCount != null) 'turnUrlCount': turnUrlCount,
    if (iceCandidatePoolSize != null)
      'iceCandidatePoolSize': iceCandidatePoolSize,
    if (iceTransportPolicy != null) 'iceTransportPolicy': iceTransportPolicy,
    if (forceRelay != null) 'forceRelay': forceRelay,
    if (allowPrivateHostCandidates != null)
      'allowPrivateHostCandidates': allowPrivateHostCandidates,
    if (connectionProfile != null) 'connectionProfile': connectionProfile,
    if (peerState != null) 'peerState': peerState,
    if (iceState != null) 'iceState': iceState,
    if (dataChannelState != null) 'dataChannelState': dataChannelState,
  };
}

extension WebRTCConnectionHandlerWait on WebRTCManager {
  Future<void> waitForConnectionSlot({
    required String transferSessionId,
    int timeoutSeconds = 90,
  }) async {
    _throwIfTransferCancelled(transferSessionId);
    bool hasConflictingActiveSession() =>
        hasConflictingSession(transferSessionId);

    if (!hasConflictingActiveSession()) {
      _logTransferState('wait_connection_slot_completed',
          transferId: transferSessionId,
          data: buildWebRTCPhaseTelemetry(
            phase: 'wait_connection_slot_completed',
            elapsedMs: 0,
            timeoutSeconds: timeoutSeconds,
            contended: false,
          ));
      return;
    }

    final blockingSessionId = _blockingTransferSessionId(transferSessionId);
    final waitStopwatch = Stopwatch()..start();
    _logTransferState('wait_connection_slot_started',
        transferId: transferSessionId,
        data: {
          ...buildWebRTCPhaseTelemetry(
            phase: 'wait_connection_slot_started',
            elapsedMs: 0,
            timeoutSeconds: timeoutSeconds,
            blockingSessionId: blockingSessionId,
            contended: true,
          ),
        });

    final deadline = DateTime.now().add(Duration(seconds: timeoutSeconds));
    while (hasConflictingActiveSession()) {
      _throwIfTransferCancelled(transferSessionId);
      if (DateTime.now().isAfter(deadline)) {
        waitStopwatch.stop();
        _logTransferState('wait_connection_slot_timed_out',
            transferId: transferSessionId,
            data: {
              ...buildWebRTCPhaseTelemetry(
                phase: 'wait_connection_slot_timed_out',
                elapsedMs: waitStopwatch.elapsedMilliseconds,
                timeoutSeconds: timeoutSeconds,
                blockingSessionId:
                    _blockingTransferSessionId(transferSessionId),
                contended: true,
              ),
            });
        throw TimeoutException(
            'Timed out waiting for an available WebRTC session slot.');
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }

    waitStopwatch.stop();
    _logTransferState('wait_connection_slot_completed',
        transferId: transferSessionId,
        data: {
          ...buildWebRTCPhaseTelemetry(
            phase: 'wait_connection_slot_completed',
            elapsedMs: waitStopwatch.elapsedMilliseconds,
            timeoutSeconds: timeoutSeconds,
            blockingSessionId: blockingSessionId,
            contended: true,
          ),
        });
  }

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
    // Stalled-ICE watchdog: if ICE is still 'checking' after 4 s with TURN
    // credentials already loaded, trigger a relay-only ICE restart rather than
    // waiting for the engine to exhaust all pairs (can take 15–30 s).
    // This collapses worst-case TURN fallback from ~30 s to ~6 s.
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

    // Start the stalled-ICE watchdog after the telemetry log so it only
    // fires if we're still alive and checking 4 s from now.
    stalledIceWatchdog = Timer(const Duration(seconds: 4), () {
      if (completer.isCompleted || stalledIceRestartFired) return;
      final session = sessionForWait();
      final peerConnection = session?.peerConnection;
      final iceState = peerConnection?.iceConnectionState;
      final isStillChecking =
          iceState == RTCIceConnectionState.RTCIceConnectionStateChecking;
      // Only fire if TURN credentials are available — there's no point in a
      // relay-only restart if we have no relay candidates to fall back to.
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

    pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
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
            WebRTCTransferCancelledException(
              _cancelFinalizationFor(session),
            ),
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
        completer.completeError(TimeoutException(
            'WebRTC connection timed out after ${timeoutSeconds}s'));
      }
    });

    return completer.future;
  }
}
