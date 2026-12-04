part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerInit on WebRTCManager {
  /// Eagerly starts a TURN configuration refresh in the background.
  /// Safe to call multiple times — deduplication is handled internally.
  /// Call this as early as possible before [startConnection] to ensure the
  /// TURN config cache is warm and [startConnection] gets a near-instant hit.
  void prewarmTurnConfiguration() {
    unawaited(_refreshTurnConfiguration().catchError((e) {
      Zap.log('WebRTC: Prewarm TURN configuration failed (non-fatal): $e');
    }));
  }

  bool isSignalingReadyForDevice(String deviceId) {
    return _myDeviceId == deviceId &&
        _signaling != null &&
        _signaling!.isListening &&
        _signaling!.listeningDeviceId == deviceId;
  }

  Future<bool> waitForSignalingReady({
    required String deviceId,
    Duration timeout = const Duration(seconds: 2),
  }) async {
    if (_myDeviceId != deviceId || !isSignalingReadyForDevice(deviceId)) {
      await init(deviceId);
    }

    if (isSignalingReadyForDevice(deviceId)) {
      return true;
    }

    final maxAttempts = (timeout.inMilliseconds / 50).ceil().clamp(1, 1000);
    for (var attempt = 0; attempt < maxAttempts; attempt += 1) {
      await Future<void>.delayed(const Duration(milliseconds: 50));
      if (isSignalingReadyForDevice(deviceId)) {
        return true;
      }
    }

    _logTransferState('signaling_readiness_timed_out', data: {
      'listenDeviceId': deviceId,
      'hasSignaling': _signaling != null,
    });
    return false;
  }

  /// Initializes the WebRTC connection handler with the local device ID.
  /// Sets up signaling listeners for offers, answers, and ICE candidates.
  Future<void> init(String myDeviceId) async {
    if (_signaling == null) {
      final user = (_auth ??
              (Zap.isRegistered<AuthService>()
                  ? Zap.find<AuthService>()
                  : null))
          ?.currentUser;
      if (user != null) {
        _signaling = WebRTCSignalingService(user.uid, db: _db);
      }
    }
    _myDeviceId = myDeviceId;
    _isInitiator = false;
    _logTransferState('signaling_init', data: {
      'listenDeviceId': myDeviceId,
    });

    _signaling?.onOffer = (data) => _guardSignalHandler(
          'offer',
          data.transferId,
          () => _handleIncomingOfferSignal(data),
        );
    _signaling?.onAnswer = (data) => _guardSignalHandler(
          'answer',
          data.transferId,
          () => _handleIncomingAnswerSignal(data),
        );
    _signaling?.onIceCandidate = (data) => _guardSignalHandler(
          'candidate',
          data.transferId,
          () => _handleIncomingIceCandidateSignal(data),
          resetOnFailure: false,
        );

    // Pre-warm TURN the instant ANY signal arrives — before offer handling
    // even starts. This overlaps the credential fetch with RTDB delivery
    // latency so that the blocking _refreshTurnConfiguration inside
    // _handleOffer is very likely a cache hit (~1ms) instead of a cold
    // Firebase Function call (~200–800ms).
    _signaling?.onFirstSignalReceived = () {
      unawaited(_refreshTurnConfiguration().catchError((e) {
        Zap.log('WebRTC: Pre-warm TURN on signal arrival failed: $e');
      }));
    };

    if (_signaling != null) await _signaling!.listen(myDeviceId);
    Zap.log(
      'WebRTC: Listening for signals on device '
      '${TransferDiagnosticsPolicy.publicId(myDeviceId)}',
    );
    _logTransferState('signaling_listening', data: {
      'listenDeviceId': myDeviceId,
    });
    Zap.log(
        'WebRTC: Proactive TURN configuration refresh triggered on device init');
    unawaited(_refreshTurnConfiguration().catchError((e) {
      Zap.log('WebRTC: Proactive TURN refresh failed on device init: $e');
    }));
  }
}
