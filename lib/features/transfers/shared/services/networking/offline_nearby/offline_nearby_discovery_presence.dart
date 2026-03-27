part of 'offline_nearby_service.dart';

extension OfflineNearbyDiscoveryPresence on OfflineNearbyService {
  void _broadcastPresence() {
    final user = _auth.currentUser;
    final socket = _socket;
    final server = _server;
    final deviceId = _deviceService.currentDeviceId;
    if (!isDiscoverable.value ||
        user == null ||
        socket == null ||
        server == null ||
        deviceId == null ||
        deviceId.isEmpty) {
      return;
    }
    final displayName =
        user.displayName ?? user.email?.split('@').first ?? 'Someone';
    final expiresAt = DateTime.now()
        .add(
          OfflineNearbyService._windowDuration +
              OfflineNearbyService._peerGracePeriod,
        )
        .millisecondsSinceEpoch;
    unawaited(Future<void>(() async {
      final payload = utf8.encode(jsonEncode({
        'type': 'presence',
        'v': OfflineNearbyService._protocolVersion,
        'uid': user.uid,
        'displayName': displayName,
        'deviceId': deviceId,
        'publicKey': await _identityPublicKeyB64(),
        'port': server.port,
        'expiresAt': expiresAt,
      }));
      socket.send(
        payload,
        InternetAddress('255.255.255.255'),
        OfflineNearbyService._discoveryPort,
      );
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
    final peers = _peerCache.values.toList(growable: false)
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
    _socket?.close();
    _socket = null;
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
