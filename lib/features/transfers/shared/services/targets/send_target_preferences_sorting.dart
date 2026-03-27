part of 'send_target_preferences_service.dart';

extension SendTargetPreferencesSorting on SendTargetPreferencesService {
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
}
