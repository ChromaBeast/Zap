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
    List<ShareableFile> files, {
    TransferSendMode mode = TransferSendMode.auto,
  }) async {
    _ensureAuthenticated();
    if (mode != TransferSendMode.local &&
        _storage?.read<String>('connection_routing_mode') == 'privacy_relay') {
      await _remoteSendWorkflow.sendFilesToFriendBatch(files, friend);
      return SmartTransferLane.remote;
    }
    if (mode != TransferSendMode.remote) {
      startDiscoveryIfNeeded();
      _maybeRefreshNetworkContext();
    }
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.friend(friend),
        files: files,
        mode: mode,
      ),
    );
    if (result.execution.terminalFailure) {
      throw StateError(
          result.execution.detail ?? 'Transfer failed after starting.');
    }
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
  }

  Future<SmartTransferLane> sendToNearbyPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    TransferSendMode mode = TransferSendMode.auto,
  }) async {
    _ensureAuthenticated();
    if (mode == TransferSendMode.remote) {
      throw StateError('Choose a device or friend to send over the internet.');
    }
    final ownDevice = peer.uid == _authService.currentUserId
        ? _deviceService.myDevices
            .where((device) => device.id == peer.deviceId)
            .firstOrNull
        : null;
    final friend = peer.uid != _authService.currentUserId
        ? _friendsProvider()
            .where((friend) =>
                friend.userId == _authService.currentUserId &&
                friend.friendUserId == peer.uid)
            .firstOrNull
        : null;
    if (mode == TransferSendMode.auto &&
        _storage?.read<String>('connection_routing_mode') == 'privacy_relay') {
      if (ownDevice != null) {
        await _remoteSendWorkflow.sendFilesToDeviceBatch(files, ownDevice);
        return SmartTransferLane.remote;
      }
      if (friend != null) {
        final gateway = _remoteSendWorkflow;
        if (gateway is! SmartTransferTargetedRemoteGateway ||
            !(gateway as SmartTransferTargetedRemoteGateway)
                .supportsTargetedFriendSend) {
          throw StateError(
              'This remote route cannot preserve the selected friend device.');
        }
        await (gateway as SmartTransferTargetedRemoteGateway)
            .sendFilesToFriendDeviceBatch(
          files,
          friend,
          recipientDeviceId: peer.deviceId,
          forceRelay: true,
        );
        return SmartTransferLane.remote;
      }
      throw StateError('Choose a device or friend to send over the internet.');
    }
    startDiscoveryIfNeeded();
    unawaited(_maybeRefreshNetworkContext());
    final result = await _autoRoute().send(
      AutoTransferJob(
        target: AutoTransferTarget.nearbyPeer(
          peer,
          device: ownDevice,
          friend: friend,
        ),
        files: files,
        mode: mode,
      ),
    );
    if (result.execution.terminalFailure) {
      throw StateError(
          result.execution.detail ?? 'Transfer failed after starting.');
    }
    return result.localLane
        ? SmartTransferLane.local
        : SmartTransferLane.remote;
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
          refreshNetworkContext: _maybeRefreshNetworkContext,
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
