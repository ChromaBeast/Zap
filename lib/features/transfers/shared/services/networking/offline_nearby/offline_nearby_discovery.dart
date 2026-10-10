part of 'offline_nearby_service.dart';

extension OfflineNearbyDiscovery on OfflineNearbyService {
  Future<bool> enable() async {
    if (isDiscoverable.value) return true;
    if (_auth.currentUser == null) {
      _setAvailability(
        LocalNearbyAvailability.startupError(
          message: AppCopy.text('ui69cd4420'),
        ),
      );
      return false;
    }
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null || deviceId.isEmpty) {
      _setAvailability(
        LocalNearbyAvailability.startupError(
          message: AppCopy.text('ui54878ff8'),
        ),
      );
      return false;
    }
    try {
      isDiscoverable.value = true;
      final ready = await ensureLocalNetworkReady();
      if (!ready) {
        isDiscoverable.value = false;
        return false;
      }
      await _ensureSecurityIdentity();
      await _offlineNearbyEnsureSocket(this);
      await _ensureServer();
      if (_server == null) {
        isDiscoverable.value = false;
        await _offlineNearbyPauseTransport(this);
        _setAvailability(
          LocalNearbyAvailability.startupError(
            message: AppCopy.text('uif36a7f67'),
          ),
        );
        return false;
      }
      _discoveryStartTime = DateTime.now();
      remainingSeconds.value = OfflineNearbyService._windowDuration.inSeconds;
      _countdownTimer?.cancel();
      _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (remainingSeconds.value > 0) remainingSeconds.value -= 1;
      });
      _expiryTimer?.cancel();
      _expiryTimer = Timer(OfflineNearbyService._windowDuration, disable);
      _restartPresenceBroadcasting();
      _startPeerPruneTimer();
      _setAvailability(
        LocalNearbyAvailability.ready(
          message:
              AppCopy.text('uic06fb671', [(formattedCountdown).toString()]),
        ),
      );
      return true;
    } catch (error) {
      isDiscoverable.value = false;
      await _offlineNearbyPauseTransport(this);
      _setAvailability(
        LocalNearbyAvailability.startupError(
          message: AppCopy.text('uib026ff84', [(error).toString()]),
        ),
      );
      return false;
    }
  }

  Future<void> disable() async {
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    _countdownTimer = null;
    _expiryTimer = null;
    isDiscoverable.value = false;
    remainingSeconds.value = 0;
    _discoveryStartTime = null;
    _acceptedRequests.clear();
    _secureSessions.clear();
    _restartPresenceBroadcasting();
    await _closeServerIfIdle(
      force: !_shouldWatchNearby && !_shouldAdvertiseOwnDevices,
    );
    await _closeSocketIfIdle(
      force: !_shouldWatchNearby && !_shouldAdvertiseOwnDevices,
    );
    await ensureLocalNetworkReady();
  }

  void startWatchingNearby() {
    _shouldWatchNearby = true;
    unawaited(_offlineNearbyStartWatchingNearbySafely(this));
  }

  void stopWatchingNearby({bool clearPeers = true}) {
    _shouldWatchNearby = false;
    if (clearPeers) _clearNearbyPeersSafely();
    unawaited(_closeSocketIfIdle(
      force: !isDiscoverable.value && !_shouldAdvertiseOwnDevices,
    ));
  }
}
