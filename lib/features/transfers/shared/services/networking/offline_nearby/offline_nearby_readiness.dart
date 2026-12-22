part of 'offline_nearby_service.dart';

extension OfflineNearbyReadiness on LocalNearbyService {
  Future<bool> ensureLocalNetworkReady() async {
    await _deviceService.refreshNetworkContext();
    if ((_deviceService.currentLocalNetworkPrefix ?? '').isEmpty) {
      _setAvailability(
        LocalNearbyAvailability.missingNetwork(
          message: AppCopy.text('uif0447a17'),
        ),
      );
      return false;
    }

    _setAvailability(
      LocalNearbyAvailability.ready(
        message: isDiscoverable.value
            ? AppCopy.text('uic06fb671', [(formattedCountdown).toString()])
            : AppCopy.text('uic52d5021'),
      ),
    );
    return true;
  }

  Future<void> startOwnDevicePresence() async {
    _shouldAdvertiseOwnDevices = true;
    await _startOwnDevicePresenceSafely();
  }

  Future<void> stopOwnDevicePresence() async {
    _shouldAdvertiseOwnDevices = false;
    _restartPresenceBroadcasting();
    await _closeServerIfIdle(
        force: !_shouldWatchNearby && !isDiscoverable.value);
    await _closeSocketIfIdle(
        force: !_shouldWatchNearby && !isDiscoverable.value);
  }

  void _restartPresenceBroadcasting() {
    if (!_shouldBroadcastPresence) {
      _broadcastTimer?.cancel();
      _broadcastTimer = null;
      return;
    }
    _broadcastPresence();
    _broadcastTimer?.cancel();
    _broadcastTimer = Timer.periodic(
      LocalNearbyService._broadcastInterval,
      (_) {
        if (_socket == null && _isLifecycleActive) {
          // Rebind after a socket error; a failure is retried next tick.
          unawaited(_offlineNearbyEnsureSocket(this).catchError((Object e) {
            Zap.log('OfflineNearby: discovery socket rebind failed: $e');
          }));
        }
        _broadcastPresence();
      },
    );
  }

  bool get _shouldBroadcastPresence =>
      isDiscoverable.value || _shouldAdvertiseOwnDevices;

  Future<void> _startOwnDevicePresenceSafely() async {
    try {
      if (!await ensureLocalNetworkReady()) {
        return;
      }
      if (!_isLifecycleActive) {
        return;
      }
      await _ensureSecurityIdentity();
      await _offlineNearbyEnsureSocket(this);
      await _ensureServer();
      _restartPresenceBroadcasting();
      _startPeerPruneTimer();
    } catch (error) {
      _setAvailability(
        LocalNearbyAvailability.startupError(
          message: AppCopy.text('uib026ff84', [(error).toString()]),
        ),
      );
      await _closeServerIfIdle(force: true);
      await _closeSocketIfIdle(force: true);
    }
  }
}
