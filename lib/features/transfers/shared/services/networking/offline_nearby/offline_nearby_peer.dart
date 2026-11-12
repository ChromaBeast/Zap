part of 'offline_nearby_service.dart';

class LocalNearbyPeer {
  final String uid;
  final String displayName;
  final String deviceId;
  final String publicKey;
  final DateTime expiresAt;
  final String address;
  final int port;
  final String visibility;

  const LocalNearbyPeer({
    required this.uid,
    required this.displayName,
    required this.deviceId,
    required this.publicKey,
    required this.expiresAt,
    required this.address,
    required this.port,
    required this.visibility,
  });

  bool get isExpired => DateTime.now().isAfter(expiresAt);
  String get key => '$uid::$deviceId::$address::$port';
  bool get isNearbyVisible => visibility == 'nearby';

  /// Friend presence is only parsed when the sender is an accepted friend,
  /// so these peers can be listed and reached over friend LAN sessions.
  bool get isFriendVisible => visibility == 'friend';
}

typedef OfflineNearbyPeer = LocalNearbyPeer;
