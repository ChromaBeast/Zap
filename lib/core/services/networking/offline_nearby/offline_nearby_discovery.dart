part of 'offline_nearby_service.dart';

extension OfflineNearbyDiscovery on OfflineNearbyService {
  Future<bool> enable() async {
    if (isDiscoverable.value) return true;
    if (_auth.currentUser == null) return false;
    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null || deviceId.isEmpty) return false;
    await _ensureSecurityIdentity();
    await _ensureSocket();
    await _ensureServer();
    if (_server == null) return false;
    isDiscoverable.value = true;
    remainingSeconds.value = OfflineNearbyService._windowDuration.inSeconds;
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (remainingSeconds.value > 0) remainingSeconds.value -= 1;
    });
    _expiryTimer?.cancel();
    _expiryTimer = Timer(OfflineNearbyService._windowDuration, disable);
    _broadcastPresence();
    _broadcastTimer?.cancel();
    _broadcastTimer = Timer.periodic(
      OfflineNearbyService._broadcastInterval,
      (_) {
        _broadcastPresence();
      },
    );
    _startPeerPruneTimer();
    return true;
  }

  Future<void> disable() async {
    _countdownTimer?.cancel();
    _expiryTimer?.cancel();
    _broadcastTimer?.cancel();
    _countdownTimer = null;
    _expiryTimer = null;
    _broadcastTimer = null;
    isDiscoverable.value = false;
    remainingSeconds.value = 0;
    _acceptedRequests.clear();
    _secureSessions.clear();
    await _closeServerIfIdle(force: true);
    await _closeSocketIfIdle(force: !_shouldWatchNearby);
  }

  void startWatchingNearby() {
    _shouldWatchNearby = true;
    unawaited(_ensureSocket());
    _startPeerPruneTimer();
  }

  void stopWatchingNearby({bool clearPeers = true}) {
    _shouldWatchNearby = false;
    if (clearPeers) _clearNearbyPeersSafely();
    unawaited(_closeSocketIfIdle(force: !isDiscoverable.value));
  }

  Future<void> _ensureSocket() async {
    if (_socket != null) return;
    final socket = await _bindDiscoverySocket();
    socket.broadcastEnabled = true;
    socket.listen(_handleSocketEvent);
    _socket = socket;
  }

  Future<RawDatagramSocket> _bindDiscoverySocket() async {
    try {
      return await RawDatagramSocket.bind(
        InternetAddress.anyIPv4,
        OfflineNearbyService._discoveryPort,
        reuseAddress: true,
        reusePort: true,
      );
    } on SocketException catch (error) {
      if (!_isReusePortUnsupported(error)) rethrow;
    } on UnsupportedError catch (error) {
      if (!_isReusePortUnsupported(error)) rethrow;
    }

    return RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      OfflineNearbyService._discoveryPort,
      reuseAddress: true,
    );
  }

  bool _isReusePortUnsupported(Object error) {
    final message = error.toString().toLowerCase();
    return message.contains('reuseport') && message.contains('not supported');
  }

  void _handleSocketEvent(RawSocketEvent event) {
    if (event != RawSocketEvent.read || _socket == null) return;
    while (true) {
      final datagram = _socket!.receive();
      if (datagram == null) break;
      final payload = _parsePresencePayload(datagram.data);
      if (payload == null) continue;
      final peer = _peerFromPayload(payload, datagram.address.address);
      if (peer == null) continue;
      _peerCache[peer.key] = peer;
    }
    _removeExpiredPeers();
    _refreshNearbyPeers();
  }

  Map<String, dynamic>? _parsePresencePayload(List<int> bytes) {
    try {
      final payload = jsonDecode(utf8.decode(bytes));
      return payload is Map<String, dynamic> ? payload : null;
    } catch (_) {
      return null;
    }
  }

  OfflineNearbyPeer? _peerFromPayload(
      Map<String, dynamic> payload, String address) {
    if (payload['type'] != 'presence' ||
        payload['v'] != OfflineNearbyService._protocolVersion) {
      return null;
    }
    final uid = payload['uid'] as String? ?? '';
    final deviceId = payload['deviceId'] as String? ?? '';
    final publicKey = payload['publicKey'] as String? ?? '';
    final port = (payload['port'] as num?)?.toInt() ?? 0;
    final expiresAtMs = (payload['expiresAt'] as num?)?.toInt() ?? 0;
    if (uid.isEmpty ||
        deviceId.isEmpty ||
        publicKey.isEmpty ||
        port <= 0 ||
        expiresAtMs <= 0) {
      return null;
    }
    if (uid == _auth.currentUser?.uid &&
        deviceId == _deviceService.currentDeviceId) {
      return null;
    }
    return OfflineNearbyPeer(
      uid: uid,
      displayName: payload['displayName'] as String? ?? 'Nearby device',
      deviceId: deviceId,
      publicKey: publicKey,
      expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAtMs),
      address: address,
      port: port,
    );
  }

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
