part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerUtils on WebRTCManager {
  static const Duration _preparedArtifactsWarmTtl = Duration(minutes: 5);

  Future<void> prewarmConnectionResources({bool force = false}) async {
    await _refreshTurnConfiguration(force: force);
    await _warmPreparedConnectionArtifacts(force: force);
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
        final testPc = await createPeerConnection(_buildRtcConfiguration());
        await testPc.close();
        _peerConnectionSupportCache = true;
        return true;
      } catch (e) {
        AppResources.log('WebRTC: Platform does not support peer connections: $e');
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

  /// Gets the platform-specific download directory for AppResources.
  Future<Directory> getDownloadDirectory() => getZapDownloadDirectory();

  Future<void> _warmPreparedConnectionArtifacts({bool force = false}) {
    if (!force) {
      final inFlight = _preparedArtifactsWarmup;
      if (inFlight != null) return inFlight;
      final warmedAt = _lastPreparedArtifactsWarmAt;
      if (warmedAt != null &&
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
        final peerConnection = await createPeerConnection(config);
        final dataChannel = await peerConnection.createDataChannel(
          'warmup',
          RTCDataChannelInit(),
        );
        await dataChannel.close();
        await peerConnection.close();
        _lastPreparedArtifactsWarmAt = DateTime.now();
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
