part of 'offline_nearby_service.dart';

extension OfflineNearbyReadiness on LocalNearbyService {
  Future<bool> ensureLocalNetworkReady({bool requestPermission = false}) async {
    final permissions = Get.find<PermissionService>();
    final locationGranted = requestPermission
        ? await permissions.requestLocationPermission()
        : await permissions.isLocationPermissionGranted();
    if (!locationGranted) {
      availabilityIssue.value =
          'Location permission is required for local discovery on Android.';
      return false;
    }

    await _deviceService.refreshNetworkContext();
    if ((_deviceService.currentLocalNetworkPrefix ?? '').isEmpty) {
      availabilityIssue.value =
          'Connect to the same Wi-Fi or hotspot to use Local Share.';
      return false;
    }

    availabilityIssue.value = null;
    return true;
  }

  Future<void> startOwnDevicePresence() async {
    _shouldAdvertiseOwnDevices = true;
    if (!await ensureLocalNetworkReady(requestPermission: false)) {
      return;
    }
    await _ensureSecurityIdentity();
    await _ensureSocket();
    await _ensureServer();
    _restartPresenceBroadcasting();
    _startPeerPruneTimer();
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
}
