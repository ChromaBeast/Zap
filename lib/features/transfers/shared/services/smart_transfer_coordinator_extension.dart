part of 'smart_transfer_coordinator.dart';

extension SmartTransferCoordinatorExtension on SmartTransferCoordinator {
  Future<void> _warmTrustedDevices() async {
    // 30-second delay after app init before starting pings to avoid contending with app startup
    await Future<void>.delayed(const Duration(seconds: 30));
    try {
      final ownerUid = _authService.currentUserId;
      if (ownerUid == null || _lanDiscoveryService == null) return;
      final devices = _deviceService.myDevices;
      
      final endpointsToPing = <LanDiscoveredEndpoint>[];
      for (final d in devices) {
        try {
          // Skip pings for endpoints cached > 1 hour to reduce network activity
          final cached = _lanDiscoveryService!.cachedEndpointForDevice(
            ownerUid,
            d.id,
            maxAge: const Duration(hours: 1),
          );
          if (cached != null) {
            endpointsToPing.add(cached);
          }
        } catch (_) {}
      }

      // Rate-limit: max 3 concurrent pings
      for (var i = 0; i < endpointsToPing.length; i += 3) {
        final chunk = endpointsToPing.skip(i).take(3);
        await Future.wait(chunk.map((cached) async {
          try {
            await _lanDiscoveryService!.pingEndpoint(cached);
          } catch (_) {}
        }));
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
    if (_storage?.read<String>('connection_routing_mode') ==
        'privacy_relay') {
      await _remoteSendWorkflow.sendFilesToFriendBatch(files, friend);
      return SmartTransferLane.remote;
    }
    startDiscoveryIfNeeded();
    _maybeRefreshNetworkContext();
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.friend(friend),
        files: files,
      ),
    );
    if (result.execution.terminalFailure) {
      throw StateError(result.execution.detail ?? 'Transfer failed after starting.');
    }
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToNearbyPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files,
  ) async {
    _ensureAuthenticated();
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.nearbyPeer(peer),
        files: files,
      ),
    );
    if (result.execution.terminalFailure) {
      throw StateError(result.execution.detail ?? 'Transfer failed after starting.');
    }
    return SmartTransferLane.local;
  }

  List<TransferTransport> _buildTransports() {
    final lanTransport = _lanDirectTransportService;
    final nativeTransport = _nearbyNativeTransportService;
    return [
      if (_localNearbyService is LocalNearbyService &&
          Zap.isRegistered<TransferSessionService>())
        FriendLanTransferTransport(
          nearby: _localNearbyService as LocalNearbyService,
          sessions: Zap.find<TransferSessionService>(),
          devices: _deviceService,
        ),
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
