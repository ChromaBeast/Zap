import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';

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

class SendTargetPreferencesService extends GetxService {
  SendTargetPreferencesService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _targetsKey = 'send.targets';
  static const _maxStoredTargets = 24;
  static const _maxRecentTargets = 6;

  final GetStorage _storage;
  final RxList<StoredSendTarget> _targets = <StoredSendTarget>[].obs;

  List<StoredSendTarget> get targets => _targets.toList(growable: false);

  @override
  void onInit() {
    super.onInit();
    _targets.assignAll(_readTargets());
  }

  List<StoredSendTarget> get recentTargets {
    final copy = targets.toList(growable: false);
    copy.sort(_compareTargets);
    return copy.take(_maxRecentTargets).toList(growable: false);
  }

  bool isFavorite(String targetId) {
    return _targets.any((target) => target.id == targetId && target.isFavorite);
  }

  void markDeviceUsed({
    required String ownerUid,
    required DeviceModel device,
  }) {
    _upsertTarget(
      StoredSendTarget(
        id: StoredSendTarget.deviceIdFor(
          userId: ownerUid,
          deviceId: device.id,
        ),
        kind: SendTargetKind.device,
        displayName: device.name,
        lastUsedAt: DateTime.now(),
        userId: ownerUid,
        deviceId: device.id,
      ),
    );
  }

  void markFriendUsed(Friend friend) {
    _upsertTarget(
      StoredSendTarget(
        id: StoredSendTarget.friendIdFor(friend.friendUserId),
        kind: SendTargetKind.friend,
        displayName: friend.friendDisplayName.isNotEmpty
            ? friend.friendDisplayName
            : friend.friendEmail,
        lastUsedAt: DateTime.now(),
        userId: friend.friendUserId,
      ),
    );
  }

  void toggleFavoriteForDevice({
    required String ownerUid,
    required DeviceModel device,
  }) {
    _toggleFavorite(
      StoredSendTarget.deviceIdFor(
        userId: ownerUid,
        deviceId: device.id,
      ),
      fallback: StoredSendTarget(
        id: StoredSendTarget.deviceIdFor(
          userId: ownerUid,
          deviceId: device.id,
        ),
        kind: SendTargetKind.device,
        displayName: device.name,
        lastUsedAt: DateTime.fromMillisecondsSinceEpoch(0),
        userId: ownerUid,
        deviceId: device.id,
      ),
    );
  }

  void toggleFavoriteForFriend(Friend friend) {
    _toggleFavorite(
      StoredSendTarget.friendIdFor(friend.friendUserId),
      fallback: StoredSendTarget(
        id: StoredSendTarget.friendIdFor(friend.friendUserId),
        kind: SendTargetKind.friend,
        displayName: friend.friendDisplayName.isNotEmpty
            ? friend.friendDisplayName
            : friend.friendEmail,
        lastUsedAt: DateTime.fromMillisecondsSinceEpoch(0),
        userId: friend.friendUserId,
      ),
    );
  }

  List<ResolvedSendTarget> resolveRecents({
    required List<DeviceModel> devices,
    required List<Friend> friends,
  }) {
    final resolved = <ResolvedSendTarget>[];
    for (final target in recentTargets) {
      if (target.isDevice) {
        final match = devices.firstWhereOrNull(
          (device) => device.id == target.deviceId,
        );
        if (match != null) {
          resolved.add(ResolvedSendTarget(stored: target, device: match));
        }
        continue;
      }
      if (target.isFriend) {
        final match = friends.firstWhereOrNull(
          (friend) => friend.friendUserId == target.userId,
        );
        if (match != null) {
          resolved.add(ResolvedSendTarget(stored: target, friend: match));
        }
      }
    }
    resolved.sort((left, right) {
      final kindOrder = left.isDevice == right.isDevice
          ? 0
          : left.isDevice
              ? -1
              : 1;
      if (kindOrder != 0) return kindOrder;
      return _compareTargets(left.stored, right.stored);
    });
    return resolved;
  }

  List<DeviceModel> sortDevices(
    List<DeviceModel> devices, {
    required String? ownerUid,
  }) {
    final sorted = devices.toList(growable: false);
    sorted.sort((left, right) {
      final leftFavorite = ownerUid == null
          ? false
          : isFavorite(
              StoredSendTarget.deviceIdFor(
                userId: ownerUid,
                deviceId: left.id,
              ),
            );
      final rightFavorite = ownerUid == null
          ? false
          : isFavorite(
              StoredSendTarget.deviceIdFor(
                userId: ownerUid,
                deviceId: right.id,
              ),
            );
      if (leftFavorite != rightFavorite) {
        return leftFavorite ? -1 : 1;
      }
      if (left.isRecentlyActive != right.isRecentlyActive) {
        return left.isRecentlyActive ? -1 : 1;
      }
      return right.lastSeen.compareTo(left.lastSeen);
    });
    return sorted;
  }

  List<Friend> sortFriends(List<Friend> friends) {
    final sorted = friends.toList(growable: false);
    sorted.sort((left, right) {
      final leftFavorite =
          isFavorite(StoredSendTarget.friendIdFor(left.friendUserId));
      final rightFavorite =
          isFavorite(StoredSendTarget.friendIdFor(right.friendUserId));
      if (leftFavorite != rightFavorite) {
        return leftFavorite ? -1 : 1;
      }
      if (left.isOnline.value != right.isOnline.value) {
        return left.isOnline.value ? -1 : 1;
      }
      final leftName = left.friendDisplayName.isNotEmpty
          ? left.friendDisplayName
          : left.friendEmail;
      final rightName = right.friendDisplayName.isNotEmpty
          ? right.friendDisplayName
          : right.friendEmail;
      return leftName.toLowerCase().compareTo(rightName.toLowerCase());
    });
    return sorted;
  }

  void _toggleFavorite(String targetId, {required StoredSendTarget fallback}) {
    final index = _targets.indexWhere((target) => target.id == targetId);
    if (index == -1) {
      _targets.insert(0, fallback.copyWith(isFavorite: true));
    } else {
      _targets[index] = _targets[index].copyWith(
        isFavorite: !_targets[index].isFavorite,
      );
    }
    _persistTargets();
  }

  void _upsertTarget(StoredSendTarget next) {
    final index = _targets.indexWhere((target) => target.id == next.id);
    if (index == -1) {
      _targets.insert(0, next);
    } else {
      _targets[index] = next.copyWith(
        isFavorite: _targets[index].isFavorite,
      );
    }
    _targets.sort(_compareTargets);
    if (_targets.length > _maxStoredTargets) {
      final favorites = _targets.where((target) => target.isFavorite).toList();
      final nonFavorites = _targets
          .where((target) => !target.isFavorite)
          .take(_maxStoredTargets - favorites.length);
      _targets
        ..clear()
        ..addAll(favorites)
        ..addAll(nonFavorites);
    }
    _persistTargets();
  }

  int _compareTargets(StoredSendTarget left, StoredSendTarget right) {
    if (left.isFavorite != right.isFavorite) {
      return left.isFavorite ? -1 : 1;
    }
    return right.lastUsedAt.compareTo(left.lastUsedAt);
  }

  void _persistTargets() {
    _storage.write(
      _targetsKey,
      _targets.map((target) => target.toJson()).toList(growable: false),
    );
  }

  List<StoredSendTarget> _readTargets() {
    final raw = _storage.read<List<dynamic>>(_targetsKey) ?? const [];
    return raw
        .whereType<Map>()
        .map(StoredSendTarget.fromJson)
        .where((target) => target.id.isNotEmpty)
        .toList(growable: false);
  }
}
