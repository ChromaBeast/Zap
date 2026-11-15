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
    service._peerCache[peer.key] = peer;
  }
  service._removeExpiredPeers();
  service._refreshNearbyPeers();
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
  final uid = payload['uid'] as String? ?? '';
  final deviceId = payload['deviceId'] as String? ?? '';
  final publicKey = payload['publicKey'] as String? ?? '';
  final visibility = payload['visibility'] as String? ?? 'nearby';
  final port = (payload['port'] as num?)?.toInt() ?? 0;
  final expiresAtMs = (payload['expiresAt'] as num?)?.toInt() ?? 0;
  if (uid.isEmpty ||
      deviceId.isEmpty ||
      publicKey.isEmpty ||
      port <= 0 ||
      expiresAtMs <= 0) {
    return null;
  }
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
    displayName: payload['displayName'] as String? ?? 'Nearby device',
    deviceId: deviceId,
    publicKey: publicKey,
    expiresAt: DateTime.fromMillisecondsSinceEpoch(expiresAtMs),
    address: address,
    port: port,
    visibility: visibility,
  );
}
