part of 'offline_nearby_service.dart';

extension OfflineNearbyMatching on LocalNearbyService {
  LocalNearbyPeer? findPeerForDevice({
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

  LocalNearbyPeer? findPeerForUser(String uid) {
    final matches = _peerCache.values.where((peer) => peer.uid == uid).toList();
    if (matches.length != 1) {
      return null;
    }
    return matches.first;
  }

  Future<LocalNearbyPeer?> waitForDevicePeer({
    required String uid,
    required String deviceId,
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    final existing = findPeerForDevice(uid: uid, deviceId: deviceId);
    if (existing != null) return existing;
    try {
      await nearbyPeers.stream
          .firstWhere((peers) =>
              peers.any((peer) => peer.uid == uid && peer.deviceId == deviceId))
          .timeout(timeout);
    } catch (_) {}
    return findPeerForDevice(uid: uid, deviceId: deviceId);
  }

  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    final existing = findPeerForUser(uid);
    if (existing != null) return existing;
    try {
      await nearbyPeers.stream
          .firstWhere(
              (peers) => peers.where((peer) => peer.uid == uid).length == 1)
          .timeout(timeout);
    } catch (_) {}
    return findPeerForUser(uid);
  }
}
