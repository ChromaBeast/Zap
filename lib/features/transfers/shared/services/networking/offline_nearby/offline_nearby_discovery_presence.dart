part of 'offline_nearby_service.dart';

extension OfflineNearbyDiscoveryPresence on OfflineNearbyService {
  void _broadcastPresence() {
    final user = _auth.currentUser;
    final socket = _socket;
    final server = _server;
    final deviceId = _deviceService.currentDeviceId;
    if (!_shouldBroadcastPresence ||
        user == null ||
        socket == null ||
        server == null ||
        deviceId == null ||
        deviceId.isEmpty) {
      return;
    }
    final int port;
    try {
      port = server.port;
    } catch (_) {
      return;
    }
    // Anyone on the network can read this. The name goes out only while the
    // user chose to be visible; friends already know whose uid it is.
    final displayName = isDiscoverable.value
        ? user.displayName ?? 'Nearby device'
        : null;
    final expiresAt = DateTime.now()
        .add(isDiscoverable.value
            ? OfflineNearbyService._windowDuration +
                OfflineNearbyService._peerGracePeriod
            : OfflineNearbyService._broadcastInterval * 2 +
                OfflineNearbyService._peerGracePeriod)
        .millisecondsSinceEpoch;
    final visibility = isDiscoverable.value ? 'nearby' : 'friend';
    unawaited(Future<void>(() async {
      try {
        final publicKey = await _identityPublicKeyB64();
        if (!_shouldBroadcastPresence || _server == null || _socket == null) {
          return;
        }
        final payload = utf8.encode(jsonEncode({
          'type': 'presence',
          'v': _nearbyPresenceWireVersion,
          'uid': user.uid,
          if (displayName != null) 'displayName': displayName,
          'deviceId': deviceId,
          'publicKey': publicKey,
          'port': port,
          'expiresAt': expiresAt,
          'visibility': visibility,
        }));
        final addresses = <InternetAddress>{
          InternetAddress('255.255.255.255'),
        };
        final localPrefix = _deviceService.currentLocalNetworkPrefix;
        if (localPrefix != null && localPrefix.isNotEmpty) {
          addresses.add(InternetAddress('$localPrefix.255'));
        }
        for (final address in addresses) {
          socket.send(
            payload,
            address,
            OfflineNearbyService._discoveryPort,
          );
        }
      } catch (error) {
        Zap.log('OfflineNearby: presence broadcast error: $error');
      }
    }));
  }

  void _startPeerPruneTimer() {
    _peerPruneTimer ??= Timer.periodic(const Duration(seconds: 3), (_) {
      _removeExpiredPeers();
      _refreshNearbyPeers();
    });
  }

  void _removeExpiredPeers() {
    _peerCache.removeWhere((_, peer) => peer.isExpired);
  }

  void _refreshNearbyPeers() {
    final peers = _peerCache.values.toList()
      ..retainWhere((peer) =>
          (peer.isNearbyVisible || peer.isFriendVisible) &&
          peer.uid != _auth.currentUser?.uid)
      ..sort((a, b) {
        final byName =
            a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase());
        if (byName != 0) return byName;
        final byUid = a.uid.compareTo(b.uid);
        return byUid != 0 ? byUid : a.deviceId.compareTo(b.deviceId);
      });
    nearbyPeers.assignAll(peers);
  }

  Future<void> _closeSocketIfIdle({required bool force}) async {
    if (!force && (_shouldWatchNearby || isDiscoverable.value)) return;
    if (!_socketInitialized && _socket == null) return;
    _socketInitialized = false;
    _socketInitFuture = null;
    final s = _socket;
    _socket = null;
    s?.close();
    if (AppPlatform.isAndroid) {
      await LocalNetworkPlatformService.releaseMulticastLock();
    }
  }

  void _clearNearbyPeersSafely() {
    _peerCache.clear();
    if (nearbyPeers.isEmpty) return;
    final phase = SchedulerBinding.instance.schedulerPhase;
    final shouldDefer = phase == SchedulerPhase.persistentCallbacks ||
        phase == SchedulerPhase.postFrameCallbacks;
    if (shouldDefer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (nearbyPeers.isNotEmpty) nearbyPeers.clear();
      });
      return;
    }
    nearbyPeers.clear();
  }
}
