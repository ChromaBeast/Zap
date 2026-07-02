part of 'smart_transfer_coordinator.dart';

extension SmartTransferCoordinatorExtension on SmartTransferCoordinator {
  Future<void> _warmTrustedDevices() async {
    try {
      final ownerUid = _authService.currentUserId;
      if (ownerUid == null || _lanDiscoveryService == null) return;
      final devices = _deviceService.myDevices;
      for (final d in devices) {
        try {
          final cached = _lanDiscoveryService!.cachedEndpointForDevice(
              ownerUid, d.id,
              maxAge: const Duration(hours: 6));
          if (cached != null) {
            unawaited(_lanDiscoveryService!.pingEndpoint(cached));
          }
        } catch (_) {}
      }
    } catch (e) {
      Zap.log('SmartTransferCoordinator: warmTrustedDevices failed: $e');
    }
  }

  Future<SmartTransferLane> sendToFriend(
    Friend friend,
    List<ShareableFile> files,
  ) async {
    _ensureAuthenticated();
    unawaited(_lanDiscoveryService?.probeNow() ?? Future<void>.value());
    unawaited(_nearbyNativeTransportService?.start() ?? Future<void>.value());
    _localNearbyService.startWatchingNearby();
    unawaited(_localNearbyService.startOwnDevicePresence());
    unawaited(_deviceService.refreshNetworkContext(syncToDatabase: false));
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.friend(friend),
        files: files,
      ),
    );
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToNearbyPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files,
  ) async {
    _ensureAuthenticated();
    await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.nearbyPeer(peer),
        files: files,
      ),
    );
    return SmartTransferLane.local;
  }

  List<TransferTransport> _buildTransports() {
    final lanTransport = _lanDirectTransportService;
    final nativeTransport = _nearbyNativeTransportService;
    return [
      if (lanTransport != null)
        LanSocketTransferTransport(
          lanTransport: lanTransport,
          lanDiscoveryService: _lanDiscoveryService,
        ),
      if (nativeTransport != null)
        NearbyNativeTransferTransport(
          nearbyNativeTransport: nativeTransport,
        ),
      NearbyCompatTransferTransport(
        localNearbyService: _localNearbyService,
      ),
      RemoteSendTransferTransport(
        remoteGateway: _remoteSendWorkflow,
      ),
    ];
  }
}
