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
        final matches = autoResumeMatchesForDevice(device);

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
        final matches = autoResumeMatchesForFriend(friend);

        for (final match in matches) {
          toggleAutoResume(match.id);
          AppToast.info(AppCopy.text(
              'ui9dd9e17a', [(friend.friendDisplayName).toString()]));
          resendEntry(match);
        }
      }
    }
  }

  /// Auto-resume rows that should resend now that [device] is back.
  List<TransferHistoryTableData> autoResumeMatchesForDevice(
      DeviceModel device) {
    return _autoResumeMatches(
      (metadata) => metadata?.targetDeviceId,
      peerId: device.id,
      peerName: device.name,
    );
  }

  /// Auto-resume rows that should resend now that [friend] is online.
  List<TransferHistoryTableData> autoResumeMatchesForFriend(Friend friend) {
    return _autoResumeMatches(
      (metadata) => metadata?.targetUid,
      peerId: friend.friendUserId,
      peerName: friend.friendDisplayName,
    );
  }

  List<TransferHistoryTableData> _autoResumeMatches(
    String? Function(TransferHistoryMetadata? metadata) storedIdOf, {
    required String peerId,
    required String peerName,
  }) {
    return history.where((entry) {
      if (!autoResumeIds.contains(entry.id)) return false;
      final metadata = metadataFor(entry);
      if (!_isRetryable(entry, metadata)) return false;
      return _matchesPeer(
        entry,
        storedId: storedIdOf(metadata),
        peerId: peerId,
        peerName: peerName,
      );
    }).toList();
  }

  bool _isRetryable(
    TransferHistoryTableData entry,
    TransferHistoryMetadata? metadata,
  ) {
    return historyOutcomeForEntry(entry, metadata: metadata)?.isRetryable ??
        false;
  }

  /// A stored peer id is authoritative: two devices can share a name. The
  /// display name is only a fallback for rows recorded without an id.
  bool _matchesPeer(
    TransferHistoryTableData entry, {
    required String? storedId,
    required String peerId,
    required String peerName,
  }) {
    if (storedId != null && storedId.isNotEmpty) return storedId == peerId;
    return entry.userOrDeviceName.toLowerCase() == peerName.toLowerCase();
  }
}
