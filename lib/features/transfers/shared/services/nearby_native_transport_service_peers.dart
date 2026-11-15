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
    return LocalNearbyPeer(
      uid: parts[0],
      deviceId: parts[1],
      displayName: parts.sublist(2).join('|'),
      publicKey: 'nearby-native',
      expiresAt: DateTime.now().add(const Duration(minutes: 5)),
      address: endpointId,
      port: 0,
      visibility: 'nearby',
    );
  }

  String _endpointNameFor({
    required String uid,
    required String deviceId,
    required String displayName,
  }) {
    final safeName = displayName.replaceAll('|', '/').trim();
    return '$uid|$deviceId|${safeName.isEmpty ? 'Zap' : safeName}';
  }

  void _refreshPeers() {
    nearbyPeers.assignAll(_peerCache.values.toList(growable: false));
  }
}
