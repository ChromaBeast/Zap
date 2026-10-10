part of 'offline_nearby_service.dart';

void _offlineNearbyHandleLifecycleState(
  LocalNearbyService service,
  AppLifecycleState state,
) {
  service._lifecycleState = state;
  if (AppPlatform.isWindows || ForegroundServiceManager.isRunning) return;
  if (state == AppLifecycleState.resumed) {
    unawaited(_offlineNearbyResumeTransport(service));
    return;
  }

  if (state == AppLifecycleState.paused ||
      state == AppLifecycleState.detached) {
    unawaited(_offlineNearbyPauseTransport(service));
  }
}

void _offlineNearbyOnClose(LocalNearbyService service) {
  for (final transfer in service.activeTransfers) {
    unawaited(
        ForegroundServiceManager.stop(transferId: 'nearby:${transfer.id}'));
  }
  WidgetsBinding.instance.removeObserver(service);
  service._authSub?.cancel();
  service._countdownTimer?.cancel();
  service._expiryTimer?.cancel();
  service._broadcastTimer?.cancel();
  service._peerPruneTimer?.cancel();
  for (final timer in service._transferCleanupTimers.values) {
    timer.cancel();
  }
  service._transferCleanupTimers.clear();
  if (service._socketInitialized || service._socket != null) {
    service._socketInitialized = false;
    service._socket?.close();
  }
  if (service._serverInitialized || service._server != null) {
    service._serverInitialized = false;
    unawaited(service._server?.close(force: true));
  }
  service._socket = null;
  service._server = null;
  service._socketInitFuture = null;
  service._serverInitFuture = null;
  service._discoveryStartTime = null;
}

void _offlineNearbySetAvailability(
  LocalNearbyService service,
  LocalNearbyAvailability value,
) {
  service.availability.value = value;
}

Future<void> _offlineNearbyPauseTransport(LocalNearbyService service) async {
  service._countdownTimer?.cancel();
  service._expiryTimer?.cancel();
  service._broadcastTimer?.cancel();
  service._peerPruneTimer?.cancel();
  service._countdownTimer = null;
  service._expiryTimer = null;
  service._broadcastTimer = null;
  service._peerPruneTimer = null;
  service._clearNearbyPeersSafely();
  await service._closeServerIfIdle(force: true);
  await service._closeSocketIfIdle(force: true);
}

Future<void> _offlineNearbyResumeTransport(LocalNearbyService service) async {
  if (!service._isLifecycleActive || service._auth.currentUser == null) {
    return;
  }
  if (service._shouldWatchNearby) {
    await _offlineNearbyStartWatchingNearbySafely(service);
  }
  if (service._shouldAdvertiseOwnDevices || service.isDiscoverable.value) {
    await service.startOwnDevicePresence();
  }
}
