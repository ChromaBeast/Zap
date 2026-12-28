part of 'offline_nearby_service.dart';

Future<void> _offlineNearbyEnsureSocket(LocalNearbyService service) async {
  if (service._socket != null) return;
  if (service._socketInitFuture != null) {
    return service._socketInitFuture;
  }
  final completer = Completer<void>();
  service._socketInitFuture = completer.future;
  try {
    if (service._socket != null) {
      completer.complete();
      return;
    }
    if (AppPlatform.isAndroid) {
      await LocalNetworkPlatformService.acquireMulticastLock();
    }
    if (service._socket != null) {
      completer.complete();
      return;
    }
    final socket = await _offlineNearbyBindDiscoverySocket(service);
    try {
      socket.broadcastEnabled = true;
      socket.listen(
        (event) => _offlineNearbyHandleSocketEvent(service, socket, event),
        onError: (Object error) =>
            _offlineNearbyHandleSocketError(service, socket, error),
      );
      service._socket = socket;
      service._socketInitialized = true;
    } catch (_) {
      socket.close();
      rethrow;
    }
    completer.complete();
  } catch (e, st) {
    completer.completeError(e, st);
    rethrow;
  } finally {
    service._socketInitFuture = null;
  }
}

Future<void> _offlineNearbyStartWatchingNearbySafely(
  LocalNearbyService service,
) async {
  try {
    if (!await service.ensureLocalNetworkReady()) {
      service._clearNearbyPeersSafely();
      return;
    }
    if (!service._isLifecycleActive) {
      return;
    }
    await _offlineNearbyEnsureSocket(service);
    service._startPeerPruneTimer();
  } catch (error) {
    service._setAvailability(
      LocalNearbyAvailability.startupError(
        message: AppCopy.text('uib026ff84', [(error).toString()]),
      ),
    );
    service._clearNearbyPeersSafely();
    await _offlineNearbyPauseTransport(service);
  }
}

Future<RawDatagramSocket> _offlineNearbyBindDiscoverySocket(
  LocalNearbyService service,
) async {
  if (AppPlatform.isAndroid) {
    return RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      LocalNearbyService._discoveryPort,
      reuseAddress: true,
    );
  }

  try {
    return await RawDatagramSocket.bind(
      InternetAddress.anyIPv4,
      LocalNearbyService._discoveryPort,
      reuseAddress: true,
      reusePort: true,
    );
  } on SocketException catch (error) {
    if (!_offlineNearbyIsReusePortUnsupported(error)) rethrow;
  } on UnsupportedError catch (error) {
    if (!_offlineNearbyIsReusePortUnsupported(error)) rethrow;
  }

  return RawDatagramSocket.bind(
    InternetAddress.anyIPv4,
    LocalNearbyService._discoveryPort,
    reuseAddress: true,
  );
}

bool _offlineNearbyIsReusePortUnsupported(Object error) {
  final message = error.toString().toLowerCase();
  return message.contains('reuseport') && message.contains('not supported');
}

void _offlineNearbyHandleSocketEvent(
  LocalNearbyService service,
  RawDatagramSocket socket,
  RawSocketEvent event,
) {
  if (service._socket != socket) {
    socket.close();
    return;
  }
  if (event != RawSocketEvent.read) return;
  while (true) {
    final datagram = socket.receive();
    if (datagram == null) break;
    final payload = _offlineNearbyParsePresencePayload(datagram.data);
    if (payload == null) continue;
    final peer = _offlineNearbyPeerFromPayload(
      service,
      payload,
      datagram.address.address,
    );
    if (peer == null) continue;
    OfflineNearbyPresenceLimits.insertCapped(
        service._peerCache, peer.key, peer);
  }
  service._removeExpiredPeers();
  service._refreshNearbyPeers();
}

/// A failed UDP send (for example, no network) arrives here as a stream error
/// and Dart closes the socket. Drop it so the next broadcast binds a new one.
void _offlineNearbyHandleSocketError(
  LocalNearbyService service,
  RawDatagramSocket socket,
  Object error,
) {
  Zap.log('OfflineNearby: discovery socket error: $error');
  if (service._socket != socket) return;
  service._socket = null;
  service._socketInitialized = false;
  socket.close();
  if (AppPlatform.isAndroid) {
    unawaited(LocalNetworkPlatformService.releaseMulticastLock());
  }
}

Map<String, dynamic>? _offlineNearbyParsePresencePayload(List<int> bytes) {
  try {
    final payload = jsonDecode(utf8.decode(bytes));
    return payload is Map<String, dynamic> ? payload : null;
  } catch (_) {
    return null;
  }
}

/// v2 and v3 apps interoperate: v3 only adds capability-negotiated streaming.
bool _isSupportedPresenceVersion(Object? v) =>
    v is int && v >= 2 && v <= LocalNearbyService._protocolVersion;

LocalNearbyPeer? _offlineNearbyPeerFromPayload(
  LocalNearbyService service,
  Map<String, dynamic> payload,
  String address,
) {
  if (payload['type'] != 'presence' ||
      !_isSupportedPresenceVersion(payload['v'])) {
    return null;
  }
  final uid = OfflineNearbyPresenceLimits.boundedString(
      payload['uid'], OfflineNearbyPresenceLimits.maxIdLength);
  final deviceId = OfflineNearbyPresenceLimits.boundedString(
      payload['deviceId'], OfflineNearbyPresenceLimits.maxIdLength);
  final publicKey = OfflineNearbyPresenceLimits.boundedString(
      payload['publicKey'], OfflineNearbyPresenceLimits.maxPublicKeyLength);
  final rawVisibility = payload['visibility'];
  final visibility = rawVisibility is String ? rawVisibility : 'nearby';
  final port = OfflineNearbyPresenceLimits.port(payload['port']);
  final expiresAt =
      OfflineNearbyPresenceLimits.clampExpiry(payload['expiresAt']);
  if (uid == null ||
      deviceId == null ||
      publicKey == null ||
      port == null ||
      expiresAt == null) {
    return null;
  }
  final rawName = payload['displayName'];
  // Friends' devices that are not openly visible leave the name out; look it
  // up here. Never for a 'nearby' packet: it is unsigned and could borrow a
  // friend's name by claiming their uid.
  final ownUser = service._auth.currentUser;
  final knownName = rawName is String && rawName.trim().isNotEmpty
      ? rawName
      : uid == ownUser?.uid
          ? ownUser?.displayName
          : visibility == 'friend'
              ? TransferAdmissionService.resolve().friendName(uid)
              : null;
  final displayName = sanitizeSenderLabel(knownName,
      maxLength: OfflineNearbyPresenceLimits.maxDisplayNameLength,
      fallback: 'Nearby device');
  if (uid == service._auth.currentUser?.uid &&
      deviceId == service._deviceService.currentDeviceId) {
    return null;
  }
  if (visibility == 'own_device' && uid != service._auth.currentUser?.uid) {
    return null;
  }
  if (visibility == 'friend' && uid != service._auth.currentUser?.uid) {
    final admission = TransferAdmissionService.resolve().evaluateIncoming(
      senderUid: uid,
      recipientUid: service._auth.currentUser?.uid,
      allowFriendClaim: true,
    );
    if (!admission.shouldNotifyForClaim) return null;
  }
  if (visibility != 'nearby' &&
      visibility != 'friend' &&
      visibility != 'own_device') {
    return null;
  }
  return LocalNearbyPeer(
    uid: uid,
    displayName: displayName,
    deviceId: deviceId,
    publicKey: publicKey,
    expiresAt: expiresAt,
    address: address,
    port: port,
    visibility: visibility,
  );
}
