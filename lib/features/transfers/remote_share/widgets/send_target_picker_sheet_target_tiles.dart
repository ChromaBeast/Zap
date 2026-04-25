part of 'send_target_picker_sheet.dart';

class _DeviceTargetGridItem extends StatelessWidget {
  const _DeviceTargetGridItem({
    required this.device,
    required this.controller,
  });

  final DeviceModel device;
  final RemoteShareController controller;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: _DeviceAvatar(device: device),
      label: device.name,
      onTap: () async {
        Get.back();
        await controller.sendFilesToDeviceAndRemember(device);
      },
      onLongPress: () {
        if (!Get.isRegistered<SendSchedulePresetService>()) return;
        final auth = Get.find<AuthService>();
        final uid = auth.currentUser?.uid;
        if (uid == null || uid.isEmpty) return;
        Get.find<SendSchedulePresetService>().addPreset(
          label: device.name,
          targetUserId: uid,
          targetDeviceId: device.id,
        );
        AppToast.success('Preset saved for ${device.name}');
      },
    );
  }
}

class _FriendTargetGridItem extends StatelessWidget {
  const _FriendTargetGridItem({
    required this.friend,
    required this.controller,
  });

  final Friend friend;
  final RemoteShareController controller;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: _FriendAvatar(friend: friend),
      label: _friendLabel(friend),
      onTap: () async {
        Get.back();
        await controller.sendFilesToFriendAndRemember(friend);
      },
      onLongPress: () {
        if (!Get.isRegistered<SendSchedulePresetService>()) return;
        Get.find<SendSchedulePresetService>().addPreset(
          label: _friendLabel(friend),
          targetUserId: friend.friendUserId,
        );
        AppToast.success('Preset saved for ${_friendLabel(friend)}');
      },
    );
  }
}

class _NearbyTargetGridItem extends StatelessWidget {
  const _NearbyTargetGridItem({
    required this.peer,
    required this.controller,
  });

  final OfflineNearbyPeer peer;
  final RemoteShareController controller;

  @override
  Widget build(BuildContext context) {
    return _TargetAvatarButton(
      avatar: const _NearbyAvatar(),
      label: peer.displayName,
      onTap: () async {
        Get.back();
        await controller.sendSelectedFilesToNearbyPeer(peer);
      },
    );
  }
}
