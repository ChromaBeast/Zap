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
  final bool lanDirectEnabled;
  final int? lanDirectPort;
  final int? lanDirectVersion;

  /// Base64 key a LAN Direct sender must prove it knows. Stored in the
  /// owner-only `private` node, so only this account's devices can read it.
  final String? lanDirectKey;

  /// Set by the backend when FCM reports this installation's token as
  /// unregistered (the app was uninstalled); cleared on re-registration.
  final DateTime? appRemovedAt;

  /// Devices are considered stale after 60 seconds without updates
  static const staleTTLSeconds = 60;

  /// Installations not seen for this long are treated as gone: reinstalls
  /// mint a new device ID and leave the old entry behind.
  static const installedTTL = Duration(days: 30);

  static const _appPlatforms = {'android', 'ios', 'windows', 'macos', 'linux'};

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
    this.lanDirectEnabled = false,
    this.lanDirectPort,
    this.lanDirectVersion,
    this.lanDirectKey,
    this.appRemovedAt,
  });

  /// Whether this entry is a real device that still has the app installed.
  /// Browser sessions are not installations, so they only count while open.
  bool get isInstalledAppDevice {
    if (appRemovedAt != null) return false;
    final platform = os.toLowerCase();
    if (platform == 'web') return isOnline;
    if (!_appPlatforms.contains(platform)) return false;
    return DateTime.now().difference(lastSeen) < installedTTL;
  }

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
      'lanDirectEnabled': lanDirectEnabled,
      'lanDirectPort': lanDirectPort,
      'lanDirectVersion': lanDirectVersion,
      'lanDirectKey': lanDirectKey,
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
      lanDirectEnabled: priv?['lanDirectEnabled'] as bool? ??
          json['lanDirectEnabled'] as bool? ??
          false,
      lanDirectPort:
          priv?['lanDirectPort'] as int? ?? json['lanDirectPort'] as int?,
      lanDirectVersion:
          priv?['lanDirectVersion'] as int? ?? json['lanDirectVersion'] as int?,
      // Only ever read from the private node: a flat value is not trusted.
      lanDirectKey: priv?['lanDirectKey'] as String?,
      appRemovedAt: switch (priv?['appRemovedAt']) {
        final int ms => DateTime.fromMillisecondsSinceEpoch(ms),
        _ => null,
      },
    );
  }

  bool isLikelySameLocalNetworkAs(String? prefix) {
    return prefix != null &&
        prefix.isNotEmpty &&
        localNetworkPrefix != null &&
        localNetworkPrefix == prefix;
  }
}
