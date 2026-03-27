class DeviceModel {
  final String id;
  final String name;
  final String os;
  final DateTime lastSeen;
  final bool isOnline;
  final String? ipAddress;
  final String? localNetworkPrefix;
  final int? sharingPort;
  final String? sharedFileName;

  /// Devices are considered stale after 60 seconds without updates
  static const staleTTLSeconds = 60;

  DeviceModel({
    required this.id,
    required this.name,
    required this.os,
    required this.lastSeen,
    required this.isOnline,
    this.ipAddress,
    this.localNetworkPrefix,
    this.sharingPort,
    this.sharedFileName,
  });

  /// Returns true if device is online AND was seen within the TTL window.
  /// This handles edge cases where devices crash without setting isOnline=false.
  bool get isRecentlyActive {
    if (!isOnline) return false;
    final elapsed = DateTime.now().difference(lastSeen).inSeconds;
    return elapsed < staleTTLSeconds;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'os': os,
      'lastSeen': lastSeen.millisecondsSinceEpoch,
      'isOnline': isOnline,
      'ipAddress': ipAddress,
      'localNetworkPrefix': localNetworkPrefix,
      'sharingPort': sharingPort,
      'sharedFileName': sharedFileName,
    };
  }

  factory DeviceModel.fromJson(String id, Map<dynamic, dynamic> json) {
    // Sensitive fields are stored under the 'private' sub-node (owner-only).
    // Fall back to the flat key for backward compatibility with old data.
    final priv = json['private'] as Map<dynamic, dynamic>?;

    return DeviceModel(
      id: id,
      name: json['name'] ?? 'Unknown Device',
      os: json['os'] ?? 'unknown',
      lastSeen: DateTime.fromMillisecondsSinceEpoch(json['lastSeen'] ?? 0),
      isOnline: json['isOnline'] ?? false,
      ipAddress: priv?['ipAddress'] as String? ?? json['ipAddress'] as String?,
      localNetworkPrefix: priv?['localNetworkPrefix'] as String? ??
          json['localNetworkPrefix'] as String?,
      sharingPort: priv?['sharingPort'] as int? ?? json['sharingPort'] as int?,
      sharedFileName: priv?['sharedFileName'] as String? ??
          json['sharedFileName'] as String?,
    );
  }

  bool isLikelySameLocalNetworkAs(String? prefix) {
    return prefix != null &&
        prefix.isNotEmpty &&
        localNetworkPrefix != null &&
        localNetworkPrefix == prefix;
  }
}
