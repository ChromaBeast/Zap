class DeviceModel {
  final String id;
  final String name;
  final String os;
  final DateTime lastSeen;
  final bool isOnline;

  DeviceModel({
    required this.id,
    required this.name,
    required this.os,
    required this.lastSeen,
    required this.isOnline,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'os': os,
      'lastSeen': lastSeen.millisecondsSinceEpoch,
      'isOnline': isOnline,
    };
  }

  factory DeviceModel.fromJson(String id, Map<dynamic, dynamic> json) {
    return DeviceModel(
      id: id,
      name: json['name'] ?? 'Unknown Device',
      os: json['os'] ?? 'unknown',
      lastSeen: DateTime.fromMillisecondsSinceEpoch(json['lastSeen'] ?? 0),
      isOnline: json['isOnline'] ?? false,
    );
  }
}
