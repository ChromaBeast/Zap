part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerUtils on WebRTCManager {
  static const Duration _preparedArtifactsWarmTtl = Duration(minutes: 5);

  Future<void> _refreshTurnForConnection({
    required bool forceRelay,
    required ConnectionPreferences preferences,
  }) async {
    if (!preferences.allowsRelay) return;
    final relayOnly = forceRelay || preferences.privacyRelay;
    try {
      final refresh = _refreshTurnConfiguration();
      if (relayOnly) {
        await refresh;
      } else {
        // Do not hold a direct offer behind a cold Firebase credential fetch.
        // The refresh continues for a relay fallback if this deadline expires.
        await refresh.timeout(const Duration(milliseconds: 750));
      }
    } catch (error) {
      if (relayOnly) rethrow;
      if (error is TimeoutException) {
        _logTransferState('turn_deadline_missed');
      }
      Zap.log('WebRTC: TURN not ready; continuing ICE setup: $error');
    }
  }

  /// Sends one anonymous timing report for this connect attempt.
  void _reportConnectTiming(
    String? transferSessionId,
    ConnectionTimingOutcome outcome,
  ) {
    final rawId = transferSessionId ?? _activeTransferSessionId;
    final publicId = TransferDiagnosticsPolicy.publicId(rawId);
    final all = debugEvents;
    final scoped = all
        .where((e) => e.transferId == rawId || e.transferId == publicId)
        .toList(growable: false);
    ConnectionTimingReporter.report(
      sessionKey: rawId ?? DateTime.now().microsecondsSinceEpoch.toString(),
      events: scoped.isEmpty ? all : scoped,
      outcome: outcome,
      relayed: currentConnectionRoute == WebRTCConnectionRoute.relayed,
    );
  }

  Future<void> prewarmConnectionResources({bool force = false}) async {
    await _refreshTurnConfiguration(force: force);
    await _warmPreparedConnectionArtifacts(force: force);
  }

  Future<RTCPeerConnection> _takeOrCreatePeerConnection(
    Map<String, dynamic> config,
  ) async {
    final prepared = _preparedPeerConnection;
    _preparedPeerExpiry?.cancel();
    _preparedPeerExpiry = null;
    _preparedPeerConnection = null;
    final matches = prepared != null &&
        prepared.connectionState !=
            RTCPeerConnectionState.RTCPeerConnectionStateClosed &&
        prepared.connectionState !=
            RTCPeerConnectionState.RTCPeerConnectionStateFailed &&
        _preparedPeerConfiguration == jsonEncode(config) &&
        _lastPreparedArtifactsWarmAt != null &&
        DateTime.now().difference(_lastPreparedArtifactsWarmAt!) <
            _preparedArtifactsWarmTtl;
    _preparedPeerConfiguration = null;
    if (prepared != null && !matches) unawaited(prepared.close());
    if (matches) return prepared;
    return _peerConnectionFactory(config);
  }

  void _closePreparedPeerConnection() {
    _preparedPeerExpiry?.cancel();
    _preparedPeerExpiry = null;
    final prepared = _preparedPeerConnection;
    _preparedPeerConnection = null;
    _preparedPeerConfiguration = null;
    _lastPreparedArtifactsWarmAt = null;
    if (prepared != null) unawaited(prepared.close());
  }

  /// Verifies if PeerConnection is supported on this platform by attempting
  /// to create and close a test connection.
  Future<bool> verifyPeerConnectionSupport() async {
    final cached = _peerConnectionSupportCache;
    if (cached != null) return cached;

    final existingProbe = _peerConnectionSupportProbe;
    if (existingProbe != null) return existingProbe;

    final probe = () async {
      try {
        await _refreshTurnConfiguration();
        final testPc = await _peerConnectionFactory(_buildRtcConfiguration());
        await testPc.close();
        _peerConnectionSupportCache = true;
        return true;
      } catch (e) {
        Zap.log('WebRTC: Platform does not support peer connections: $e');
        _peerConnectionSupportCache = false;
        return false;
      } finally {
        _peerConnectionSupportProbe = null;
      }
    }();
    _peerConnectionSupportProbe = probe;
    return probe;
  }

  /// Checks if network permissions are required on this platform.
  bool requiresNetworkPermissions() {
    if (kIsWeb) return false;
    if (Platform.isAndroid) return true;
    if (Platform.isIOS) return false;
    if (Platform.isWindows) return true;
    return false;
  }

  /// Gets the platform-specific download directory for Zap.
  Future<Directory> getDownloadDirectory() => getZapDownloadDirectory();

  Future<void> _warmPreparedConnectionArtifacts({bool force = false}) {
    if (!force) {
      final inFlight = _preparedArtifactsWarmup;
      if (inFlight != null) return inFlight;
      final warmedAt = _lastPreparedArtifactsWarmAt;
      if (_preparedPeerConnection != null &&
          warmedAt != null &&
          DateTime.now().difference(warmedAt) < _preparedArtifactsWarmTtl) {
        return Future.value();
      }
    }

    final warmup = () async {
      if (_peerConnection != null || hasActiveTransferAdmission) {
        _logTransferState('connection_artifacts_warm_skipped_active_session');
        return;
      }
      try {
        final config = _buildRtcConfiguration();
        final peerConnection = await _peerConnectionFactory(config);
        if (_peerConnection != null || hasActiveTransferAdmission) {
          await peerConnection.close();
          return;
        }
        _closePreparedPeerConnection();
        _preparedPeerConnection = peerConnection;
        _preparedPeerConfiguration = jsonEncode(config);
        _lastPreparedArtifactsWarmAt = DateTime.now();
        _preparedPeerExpiry = Timer(
          _preparedArtifactsWarmTtl,
          _closePreparedPeerConnection,
        );
        _logTransferState('connection_artifacts_warmed', data: {
          'iceTransportPolicy': config['iceTransportPolicy'],
          'iceCandidatePoolSize': config['iceCandidatePoolSize'],
        });
      } catch (error) {
        _logTransferState('connection_artifacts_warm_failed', data: {
          'error': error.toString(),
        });
      } finally {
        _preparedArtifactsWarmup = null;
      }
    }();
    _preparedArtifactsWarmup = warmup;
    return warmup;
  }
}
