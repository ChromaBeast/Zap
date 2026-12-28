part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServicePeers on NearbyNativeTransportService {
  Future<LocalNearbyPeer?> _waitForPeer(
    LocalNearbyPeer? Function() find,
    Duration timeout,
  ) async {
    final found = Completer<void>();
    // Subscribe before checking, so a peer discovered in between is not missed.
    final subscription = nearbyPeers.stream.listen((_) {
      if (!found.isCompleted && find() != null) found.complete();
    });
    try {
      if (find() == null) {
        await found.future.timeout(timeout, onTimeout: () {});
      }
    } finally {
      await subscription.cancel();
    }
    return find();
  }

  LocalNearbyPeer? _findPeerForDevice({
    required String uid,
    required String deviceId,
  }) {
    for (final peer in _peerCache.values) {
      if (peer.uid == uid && peer.deviceId == deviceId) {
        return peer;
      }
    }
    return null;
  }

  LocalNearbyPeer? _findPeerForUser(String uid) {
    for (final peer in _peerCache.values) {
      if (peer.uid == uid) {
        return peer;
      }
    }
    return null;
  }

  LocalNearbyPeer? _peerFromEndpoint(String endpointId, String endpointName) {
    final parts = endpointName.split('|');
    if (parts.length < 3) return null;
    // Older versions put their account and device ids here. Anyone can copy
    // them, so they never prove who the peer is.
    final uid = OfflineNearbyPresenceLimits.boundedString(
        parts[0], OfflineNearbyPresenceLimits.maxIdLength);
    final deviceId = OfflineNearbyPresenceLimits.boundedString(
        parts[1], OfflineNearbyPresenceLimits.maxIdLength);
    if (uid == null || deviceId == null) return null;
    return LocalNearbyPeer(
      uid: uid,
      deviceId: deviceId,
      displayName: sanitizeSenderLabel(parts.sublist(2).join('|'),
          senderId: endpointId),
      publicKey: 'nearby-native',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      address: endpointId,
      port: 0,
      visibility: 'nearby',
    );
  }

  /// Every device in radio range reads this name, so it carries a random tag
  /// where older versions put the account and device ids, and never the email.
  String _endpointNameFor({required String? displayName}) {
    const alphabet = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final random = Random.secure();
    final tag = _radio.tag ??= List.generate(
        12, (_) => alphabet[random.nextInt(alphabet.length)]).join();
    // Nearby allows about 130 bytes for the whole name.
    final name = sanitizeSenderLabel(displayName?.replaceAll('|', '/'),
        maxLength: 24, fallback: 'Zap');
    return '$tag|$tag|$name';
  }

  void _refreshPeers() {
    nearbyPeers.assignAll(_peerCache.values.toList(growable: false));
  }
}
