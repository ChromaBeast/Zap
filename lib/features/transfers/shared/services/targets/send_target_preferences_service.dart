import 'package:zap/shared/state/app_runtime.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/features/friends/models/friend_model.dart';

part 'send_target_preferences_models.dart';
part 'send_target_preferences_sorting.dart';

class SendTargetPreferencesService extends AppResource {
  SendTargetPreferencesService({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  static const _targetsKey = 'send.targets';
  static const _maxStoredTargets = 24;
  static const _maxRecentTargets = 6;

  final GetStorage _storage;
  final AppSignalList<StoredSendTarget> _targets = <StoredSendTarget>[].signal;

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
