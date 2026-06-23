part of 'lan_discovery_service.dart';

class LanDiscoveredEndpoint {
  const LanDiscoveredEndpoint({
    required this.serviceName,
    required this.host,
    required this.port,
    required this.deviceId,
    required this.ownerUid,
    required this.version,
    required this.displayName,
    required this.discoveredAt,
  });

  final String serviceName;
  final String host;
  final int port;
  final String deviceId;
  final String ownerUid;
  final int version;
  final String displayName;
  final DateTime discoveredAt;

  String get cacheKey => '$ownerUid::$deviceId';

  Map<String, dynamic> toJson() {
    return {
      'serviceName': serviceName,
      'host': host,
      'port': port,
      'deviceId': deviceId,
      'ownerUid': ownerUid,
      'version': version,
      'displayName': displayName,
      'discoveredAt': discoveredAt.millisecondsSinceEpoch,
    };
  }

  factory LanDiscoveredEndpoint.fromJson(Map<dynamic, dynamic> json) {
    return LanDiscoveredEndpoint(
      serviceName: json['serviceName'] as String? ?? 'Zap LAN',
      host: json['host'] as String? ?? '',
      port: json['port'] as int? ?? 0,
      deviceId: json['deviceId'] as String? ?? '',
      ownerUid: json['ownerUid'] as String? ?? '',
      version: json['version'] as int? ?? 1,
      displayName: json['displayName'] as String? ?? 'Zap LAN',
      discoveredAt: DateTime.fromMillisecondsSinceEpoch(
        json['discoveredAt'] as int? ?? 0,
      ),
    );
  }
}
