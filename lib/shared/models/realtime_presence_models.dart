class PresenceDeviceEntry {
  final bool isOnline;
  final int lastSeen;

  const PresenceDeviceEntry({
    required this.isOnline,
    required this.lastSeen,
  });

  factory PresenceDeviceEntry.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    return PresenceDeviceEntry(
      isOnline: data['isOnline'] == true,
      lastSeen: (data['lastSeen'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'isOnline': isOnline,
      'lastSeen': lastSeen,
    };
  }
}

class PresenceSnapshot {
  final Map<String, PresenceDeviceEntry> devices;

  const PresenceSnapshot({required this.devices});

  factory PresenceSnapshot.fromMap(Map<dynamic, dynamic> raw) {
    final mapped = <String, PresenceDeviceEntry>{};
    for (final entry in raw.entries) {
      final value = entry.value;
      if (value is Map) {
        mapped[entry.key.toString()] = PresenceDeviceEntry.fromMap(value);
      }
    }
    return PresenceSnapshot(devices: mapped);
  }

  bool isAnyDeviceOnline({required int staleCutoffMs}) {
    return devices.values.any((device) {
      return device.isOnline && device.lastSeen >= staleCutoffMs;
    });
  }
}

class DiscoveryWindowPayload {
  final String uid;
  final String displayName;
  final String deviceId;
  final int expiresAtMs;
  final String networkHintHash;
  final int? openedAtMs;
  final int? webrtcReadyAtMs;
  final int? webrtcProtocolVersion;
  final bool supportsCandidateBatching;

  const DiscoveryWindowPayload({
    required this.uid,
    required this.displayName,
    required this.deviceId,
    required this.expiresAtMs,
    required this.networkHintHash,
    this.openedAtMs,
    this.webrtcReadyAtMs,
    this.webrtcProtocolVersion,
    this.supportsCandidateBatching = false,
  });

  factory DiscoveryWindowPayload.fromMap(Map<dynamic, dynamic> raw) {
    final data = Map<String, dynamic>.from(raw);
    return DiscoveryWindowPayload(
      uid: data['uid'] as String? ?? '',
      displayName: data['displayName'] as String? ?? 'Unknown',
      deviceId: data['deviceId'] as String? ?? '',
      expiresAtMs: (data['expiresAt'] as num?)?.toInt() ?? 0,
      networkHintHash: data['networkHintHash'] as String? ?? '',
      openedAtMs: (data['openedAt'] as num?)?.toInt(),
      webrtcReadyAtMs: (data['webrtcReadyAt'] as num?)?.toInt(),
      webrtcProtocolVersion: (data['webrtcProtocolVersion'] as num?)?.toInt(),
      supportsCandidateBatching:
          data['supportsCandidateBatching'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'displayName': displayName,
      'deviceId': deviceId,
      'expiresAt': expiresAtMs,
      'networkHintHash': networkHintHash,
      if (openedAtMs != null) 'openedAt': openedAtMs,
      if (webrtcReadyAtMs != null) 'webrtcReadyAt': webrtcReadyAtMs,
      if (webrtcProtocolVersion != null)
        'webrtcProtocolVersion': webrtcProtocolVersion,
      'supportsCandidateBatching': supportsCandidateBatching,
    };
  }
}
