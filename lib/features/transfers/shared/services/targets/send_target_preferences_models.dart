part of 'send_target_preferences_service.dart';

enum SendTargetKind {
  device,
  friend,
}

class StoredSendTarget {
  const StoredSendTarget({
    required this.id,
    required this.kind,
    required this.displayName,
    required this.lastUsedAt,
    this.userId,
    this.deviceId,
    this.isFavorite = false,
  });

  final String id;
  final SendTargetKind kind;
  final String displayName;
  final DateTime lastUsedAt;
  final String? userId;
  final String? deviceId;
  final bool isFavorite;

  bool get isDevice => kind == SendTargetKind.device;
  bool get isFriend => kind == SendTargetKind.friend;

  StoredSendTarget copyWith({
    String? displayName,
    DateTime? lastUsedAt,
    bool? isFavorite,
  }) {
    return StoredSendTarget(
      id: id,
      kind: kind,
      displayName: displayName ?? this.displayName,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      userId: userId,
      deviceId: deviceId,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'kind': kind.name,
      'displayName': displayName,
      'lastUsedAt': lastUsedAt.millisecondsSinceEpoch,
      if (userId != null) 'userId': userId,
      if (deviceId != null) 'deviceId': deviceId,
      'isFavorite': isFavorite,
    };
  }

  factory StoredSendTarget.fromJson(Map<dynamic, dynamic> json) {
    final kindValue = json['kind'] as String? ?? SendTargetKind.device.name;
    return StoredSendTarget(
      id: json['id'] as String? ?? '',
      kind: SendTargetKind.values.firstWhereOrNull(
            (value) => value.name == kindValue,
          ) ??
          SendTargetKind.device,
      displayName: json['displayName'] as String? ?? 'Unknown target',
      lastUsedAt: DateTime.fromMillisecondsSinceEpoch(
        (json['lastUsedAt'] as num?)?.toInt() ?? 0,
      ),
      userId: json['userId'] as String?,
      deviceId: json['deviceId'] as String?,
      isFavorite: json['isFavorite'] == true,
    );
  }

  static String deviceIdFor({
    required String userId,
    required String deviceId,
  }) {
    return 'device:$userId:$deviceId';
  }

  static String friendIdFor(String friendUserId) => 'friend:$friendUserId';
}

class ResolvedSendTarget {
  const ResolvedSendTarget({
    required this.stored,
    this.device,
    this.friend,
  });

  final StoredSendTarget stored;
  final DeviceModel? device;
  final Friend? friend;

  bool get isDevice => stored.isDevice;
  bool get isFriend => stored.isFriend;
  bool get isAvailable => device != null || friend != null;
  String get id => stored.id;
}
