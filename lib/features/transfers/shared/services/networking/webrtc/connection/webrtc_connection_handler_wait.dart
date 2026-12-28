part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerWait on WebRTCManager {
  /// How long ICE may sit in `checking` before we force a relay-only restart.
  static const Duration _stalledIceWatchdogDelay = Duration(milliseconds: 2500);

  /// Cadence for the fallback poller.
  static const Duration _statePollInterval = Duration(milliseconds: 250);

  Future<void> waitUntilConnected({
    int timeoutSeconds = 30,
    String? transferSessionId,
  }) {
    return _ConnectWait(
      this,
      transferSessionId: transferSessionId,
      timeoutSeconds: timeoutSeconds,
    ).run();
  }
}

/// One [WebRTCConnectionHandlerWait.waitUntilConnected] call: completes when
/// the data channel opens, and fails on cancel, a closed session, a terminal
/// peer or ICE state, or the timeout. A stalled ICE check triggers one
/// relay-only restart.
class _ConnectWait {
  _ConnectWait(
    this._manager, {
    required this.transferSessionId,
    required this.timeoutSeconds,
  });

  final WebRTCManager _manager;
  final String? transferSessionId;
  final int timeoutSeconds;
  final _stopwatch = Stopwatch()..start();
  final _completer = Completer<void>();
  Timer? _pollTimer;
  Timer? _timeoutTimer;
  Timer? _stalledIceWatchdog;
  bool _stalledIceRestartFired = false;
  WebRTCTransferSession? _listenerSession;
  void Function()? _openListener;

  WebRTCTransferSession? _currentSession() {
    final id = transferSessionId;
    if (id == null) return _manager._session;
    return _manager._sessionStore.sessionFor(id);
  }

  String _peerState(WebRTCTransferSession? s) =>
      s?.connectionState ?? _manager.connectionState.value;
  String _iceState(WebRTCTransferSession? s) =>
      s?.iceConnectionState ?? _manager.iceConnectionState.value;
  String _dataState(WebRTCTransferSession? s) =>
      s?.dataChannelState ?? _manager.dataChannelState.value;

  void _logPhase(
    String phase,
    WebRTCTransferSession? session, {
    bool atStart = false,
    String? peerState,
    String? iceState,
  }) {
    _manager._logTransferState(phase, data: {
      ...buildWebRTCPhaseTelemetry(
        phase: phase,
        elapsedMs: atStart ? 0 : _stopwatch.elapsedMilliseconds,
        timeoutSeconds: timeoutSeconds,
        peerState: peerState ?? _peerState(session),
        iceState: iceState ?? _iceState(session),
        dataChannelState: _dataState(session),
      ),
    });
  }

  Future<void> run() {
    final initialSession = _currentSession();
    final id = transferSessionId;
    if (id != null) {
      _manager._throwIfTransferCancelled(id);
    }
    if (initialSession?.dataChannel?.state ==
        RTCDataChannelState.RTCDataChannelOpen) {
      _logPhase('wait_open_skipped_already_open', initialSession,
          atStart: true);
      return Future<void>.value();
    }

    _listenerSession = initialSession;
    _logPhase('wait_open_started', initialSession, atStart: true);
    _stalledIceWatchdog = Timer(
        WebRTCConnectionHandlerWait._stalledIceWatchdogDelay,
        _onStalledIceCheck);

    _tryCompleteOnOpen(initialSession);
    if (_completer.isCompleted) return _completer.future;

    final listener =
        _openListener = () => _tryCompleteOnOpen(_currentSession());
    _listenerSession?.dataChannelOpenListeners.add(listener);

    _pollTimer =
        Timer.periodic(WebRTCConnectionHandlerWait._statePollInterval, (_) {
      _poll();
    });
    _timeoutTimer = Timer(Duration(seconds: timeoutSeconds), _onTimeout);
    return _completer.future;
  }

  void _detach() {
    _pollTimer?.cancel();
    _timeoutTimer?.cancel();
    _stalledIceWatchdog?.cancel();
    final listener = _openListener;
    _openListener = null;
    if (listener != null) {
      _listenerSession?.dataChannelOpenListeners.remove(listener);
    }
    _stopwatch.stop();
  }

  void _fail(Object error) {
    if (!_completer.isCompleted) _completer.completeError(error);
  }

  void _tryCompleteOnOpen(WebRTCTransferSession? session) {
    if (session?.dataChannel?.state != RTCDataChannelState.RTCDataChannelOpen) {
      return;
    }
    _detach();
    _logPhase('wait_open_completed', session);
    if (!_completer.isCompleted) _completer.complete();
    _manager._reportConnectTiming(
        transferSessionId, ConnectionTimingOutcome.success);
  }

  void _onStalledIceCheck() {
    if (_completer.isCompleted || _stalledIceRestartFired) return;
    final session = _currentSession();
    final iceState = session?.peerConnection?.iceConnectionState;
    final isStillChecking =
        iceState == RTCIceConnectionState.RTCIceConnectionStateChecking;
    final hasTurn = !(_manager._turnCredentialsService
            ?.cachedCredentialsExpireWithin(const Duration(hours: 1)) ??
        true);
    if (!isStillChecking || !hasTurn || _stalledIceRestartFired) return;
    _stalledIceRestartFired = true;
    const delay = WebRTCConnectionHandlerWait._stalledIceWatchdogDelay;
    _manager._logTransferState('ice_stalled_watchdog_triggered', data: {
      'iceState': iceState.toString(),
      'hasTurnCredentials': hasTurn,
      'watchdogMs': delay.inMilliseconds,
    });
    Zap.log('WebRTC: ICE stalled after ${delay.inMilliseconds}ms — '
        'triggering relay-only restart');
    unawaited(_manager
        ._restartIce(forceRelay: true, transferSessionId: transferSessionId)
        .catchError((e) {
      Zap.log('WebRTC: Stalled-ICE relay restart failed: $e');
    }));
  }

  void _poll() {
    final session = _currentSession();
    final id = transferSessionId;
    if (id != null &&
        session != null &&
        _manager._sessionCancelMatches(session)) {
      _detach();
      _fail(WebRTCTransferCancelledException(
          _manager._cancelFinalizationFor(session)));
      return;
    }
    if (id != null && session == null) {
      _detach();
      _fail(StateError('Transfer session $id was closed.'));
      return;
    }

    if (session?.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _tryCompleteOnOpen(session);
      return;
    }

    final peerConnection = session?.peerConnection;
    final peerState = peerConnection?.connectionState;
    final iceState = peerConnection?.iceConnectionState;
    final peerStateText = _peerState(session);
    final iceStateText = _iceState(session);
    final isTerminalFailure =
        peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
            peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
            iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
            iceState == RTCIceConnectionState.RTCIceConnectionStateClosed ||
            peerStateText.contains('Failed') ||
            peerStateText.contains('Closed') ||
            iceStateText.contains('Failed') ||
            iceStateText.contains('Closed');
    if (!isTerminalFailure) return;
    _detach();
    _logPhase('wait_open_failed_state', session,
        peerState: peerState?.toString() ?? peerStateText,
        iceState: iceState?.toString() ?? iceStateText);
    if (!_completer.isCompleted) {
      _manager.forceInvalidateTurnCredentials();
      _manager._reportConnectTiming(
          transferSessionId, ConnectionTimingOutcome.failed);
      _completer.completeError(TimeoutException(
          'WebRTC connection failed (direct and relay paths failed).'));
    }
  }

  void _onTimeout() {
    _detach();
    _logPhase('wait_open_timed_out', _currentSession());
    if (!_completer.isCompleted) {
      _manager.forceInvalidateTurnCredentials();
      _manager._reportConnectTiming(
          transferSessionId, ConnectionTimingOutcome.timeout);
      _completer.completeError(TimeoutException(
          'WebRTC connection timed out after ${timeoutSeconds}s '
          '(peer unreachable).'));
    }
  }
}
