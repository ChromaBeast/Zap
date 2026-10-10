part of 'history_feature_state.dart';

extension HistoryFeatureStateAutoResume on HistoryFeatureState {
  void _initAutoResumeListeners() {
    if (Zap.isRegistered<DeviceService>()) {
      _devicesResumeSub =
          Zap.find<DeviceService>().myDevices.stream.listen((devices) {
        _checkAutoResumeForDevices(devices);
      });
    }
    if (Zap.isRegistered<FriendsService>()) {
      _friendsResumeSub =
          Zap.find<FriendsService>().friends.stream.listen((friends) {
        _checkAutoResumeForFriends(friends);
      });
    }
  }

  void toggleAutoResume(String id) {
    if (autoResumeIds.contains(id)) {
      autoResumeIds.remove(id);
    } else {
      autoResumeIds.add(id);
    }
  }

  bool isAutoResumeEnabled(String id) {
    return autoResumeIds.contains(id);
  }

  void _checkAutoResumeForDevices(List<DeviceModel> devices) {
    if (autoResumeIds.isEmpty) return;

    for (final device in devices) {
      if (device.isRecentlyActive) {
        final matches = history.where((entry) {
          if (!autoResumeIds.contains(entry.id)) return false;
          final status = entry.status.toLowerCase();
          final isFailed = status == 'failed' ||
              status == 'cancelled' ||
              status == 'timedout' ||
              status == 'timeout';
          if (!isFailed) return false;

          final metadata = metadataFor(entry);
          return metadata?.targetDeviceId == device.id ||
              entry.userOrDeviceName.toLowerCase() == device.name.toLowerCase();
        }).toList();

        for (final match in matches) {
          toggleAutoResume(match.id);
          AppToast.info(AppCopy.text('uie369b5f1', [(device.name).toString()]));
          resendEntry(match);
        }
      }
    }
  }

  void _checkAutoResumeForFriends(List<Friend> friends) {
    if (autoResumeIds.isEmpty) return;

    for (final friend in friends) {
      if (friend.isOnline.value) {
        final matches = history.where((entry) {
          if (!autoResumeIds.contains(entry.id)) return false;
          final status = entry.status.toLowerCase();
          final isFailed = status == 'failed' ||
              status == 'cancelled' ||
              status == 'timedout' ||
              status == 'timeout';
          if (!isFailed) return false;

          final metadata = metadataFor(entry);
          return metadata?.targetUid == friend.friendUserId ||
              entry.userOrDeviceName.toLowerCase() ==
                  friend.friendDisplayName.toLowerCase();
        }).toList();

        for (final match in matches) {
          toggleAutoResume(match.id);
          AppToast.info(AppCopy.text(
              'ui9dd9e17a', [(friend.friendDisplayName).toString()]));
          resendEntry(match);
        }
      }
    }
  }
}
