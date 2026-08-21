/// Strongly typed presence payload for Offline Nearby discovery.
class OfflineNearbyPresencePayload {
  final String type;
  final int version;
  final String uid;
  final String deviceId;
  final String deviceName;
  final String deviceType;
  final String publicKey;
  final String visibility;
  final int port;
  final int expiresAtMs;
  final Map<String, dynamic> raw;

  const OfflineNearbyPresencePayload({
    required this.type,
    required this.version,
    required this.uid,
    required this.deviceId,
    required this.deviceName,
    required this.deviceType,
    required this.publicKey,
    required this.visibility,
    required this.port,
    required this.expiresAtMs,
    this.raw = const <String, dynamic>{},
  });

  factory OfflineNearbyPresencePayload.fromMap(Map<String, dynamic> map) {
    return OfflineNearbyPresencePayload(
      type: map['type']?.toString() ?? '',
      version: (map['v'] as num?)?.toInt() ?? 0,
      uid: map['uid']?.toString() ?? '',
      deviceId: map['deviceId']?.toString() ?? '',
      deviceName: map['deviceName']?.toString() ?? '',
      deviceType: map['deviceType']?.toString() ?? '',
      publicKey: map['publicKey']?.toString() ?? '',
      visibility: map['visibility']?.toString() ?? 'nearby',
      port: (map['port'] as num?)?.toInt() ?? 0,
      expiresAtMs: (map['expiresAt'] as num?)?.toInt() ?? 0,
      raw: map,
    );
  }

  Map<String, dynamic> toMap() {
    if (raw.isNotEmpty) return raw;
    return <String, dynamic>{
      'type': type,
      'v': version,
      'uid': uid,
      'deviceId': deviceId,
      'deviceName': deviceName,
      'deviceType': deviceType,
      'publicKey': publicKey,
      'visibility': visibility,
      'port': port,
      'expiresAt': expiresAtMs,
    };
  }
}
