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
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final peer = findPeerForDevice(uid: uid, deviceId: deviceId);
      if (peer != null) {
        return peer;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }
    return findPeerForDevice(uid: uid, deviceId: deviceId);
  }

  Future<LocalNearbyPeer?> waitForUserPeer(
    String uid, {
    Duration timeout = const Duration(milliseconds: 1500),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (DateTime.now().isBefore(deadline)) {
      final peer = findPeerForUser(uid);
      if (peer != null) {
        return peer;
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }
    return findPeerForUser(uid);
  }
}
