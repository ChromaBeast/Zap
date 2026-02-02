class DeviceModel {
  final String id;
  final String name;
  final String os;
  final DateTime lastSeen;
  final bool isOnline;
  final String? ipAddress;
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
      'sharingPort': sharingPort,
      'sharedFileName': sharedFileName,
    };
  }

  factory DeviceModel.fromJson(String id, Map<dynamic, dynamic> json) {
    return DeviceModel(
      id: id,
      name: json['name'] ?? 'Unknown Device',
      os: json['os'] ?? 'unknown',
      lastSeen: DateTime.fromMillisecondsSinceEpoch(json['lastSeen'] ?? 0),
      isOnline: json['isOnline'] ?? false,
      ipAddress: json['ipAddress'],
      sharingPort: json['sharingPort'],
      sharedFileName: json['sharedFileName'],
    );
  }
}
