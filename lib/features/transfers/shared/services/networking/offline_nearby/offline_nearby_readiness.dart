part of 'offline_nearby_service.dart';

extension OfflineNearbyReadiness on LocalNearbyService {
  Future<bool> ensureLocalNetworkReady({bool requestPermission = false}) async {
    final permissions = AppResources.find<PermissionService>();
    final locationGranted = requestPermission
        ? await permissions.requestLocationPermission()
        : await permissions.isLocationPermissionGranted();
    if (!locationGranted) {
      _setAvailability(
        LocalNearbyAvailability.missingPermission(
          message:
              'Location permission is required for local discovery on Android.',
        ),
      );
      return false;
    }

    await _deviceService.refreshNetworkContext();
    if ((_deviceService.currentLocalNetworkPrefix ?? '').isEmpty) {
      _setAvailability(
        LocalNearbyAvailability.missingNetwork(
          message: 'Connect to the same Wi-Fi or hotspot to use Local Share.',
        ),
      );
      return false;
    }

    _setAvailability(
      LocalNearbyAvailability.ready(
        message: isDiscoverable.value
            ? 'Visible nearby for $formattedCountdown'
            : 'Nearby is ready.',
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
    await _closeServerIfIdle(force: !_shouldWatchNearby && !isDiscoverable.value);
    await _closeSocketIfIdle(force: !_shouldWatchNearby && !isDiscoverable.value);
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
      (_) => _broadcastPresence(),
    );
  }

  bool get _shouldBroadcastPresence =>
      isDiscoverable.value || _shouldAdvertiseOwnDevices;

  Future<void> _startOwnDevicePresenceSafely() async {
    try {
      if (!await ensureLocalNetworkReady(requestPermission: false)) {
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
          message: 'Nearby could not start. $error',
        ),
      );
      await _closeServerIfIdle(force: true);
      await _closeSocketIfIdle(force: true);
    }
  }
}
