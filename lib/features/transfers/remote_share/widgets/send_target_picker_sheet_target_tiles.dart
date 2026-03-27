part of 'send_target_picker_sheet.dart';

class _RecentTargetTile extends StatelessWidget {
  const _RecentTargetTile({
    required this.target,
    required this.controller,
    required this.ownerUid,
  });

  final ResolvedSendTarget target;
  final RemoteShareController controller;
  final String? ownerUid;

  @override
  Widget build(BuildContext context) {
    if (target.device != null) {
      return _DeviceTargetTile(
        device: target.device!,
        controller: controller,
        ownerUid: ownerUid,
        sectionLabel: 'Recent device',
      );
    }
    return _FriendTargetTile(
      friend: target.friend!,
      controller: controller,
      sectionLabel: 'Recent friend',
    );
  }
}

class _DeviceTargetTile extends StatelessWidget {
  const _DeviceTargetTile({
    required this.device,
    required this.controller,
    required this.ownerUid,
    this.sectionLabel,
  });

  final DeviceModel device;
  final RemoteShareController controller;
  final String? ownerUid;
  final String? sectionLabel;

  @override
  Widget build(BuildContext context) {
    final targetPrefs = Get.find<SendTargetPreferencesService>();
    final favoriteId = ownerUid == null
        ? null
        : StoredSendTarget.deviceIdFor(userId: ownerUid!, deviceId: device.id);
    final isFavorite = favoriteId != null && targetPrefs.isFavorite(favoriteId);
    return _TargetTileShell(
      leading: _DeviceAvatar(device: device),
      title: device.name,
      subtitle: sectionLabel ??
          (device.isRecentlyActive
              ? 'Signed in on your account and available now'
              : 'Signed in on your account'),
      onTap: () async {
        Get.back();
        await controller.sendFilesToDeviceAndRemember(device);
      },
      trailing: favoriteId == null
          ? null
          : _FavoriteButton(
              isFavorite: isFavorite,
              onPressed: () {
                targetPrefs.toggleFavoriteForDevice(
                  ownerUid: ownerUid!,
                  device: device,
                );
              },
            ),
    );
  }
}

class _FriendTargetTile extends StatelessWidget {
  const _FriendTargetTile({
    required this.friend,
    required this.controller,
    this.sectionLabel,
  });

  final Friend friend;
  final RemoteShareController controller;
  final String? sectionLabel;

  @override
  Widget build(BuildContext context) {
    final targetPrefs = Get.find<SendTargetPreferencesService>();
    final isFavorite =
        targetPrefs.isFavorite(StoredSendTarget.friendIdFor(friend.friendUserId));
    final displayName = friend.friendDisplayName.isNotEmpty
        ? friend.friendDisplayName
        : friend.friendEmail;
    return _TargetTileShell(
      leading: _FriendAvatar(friend: friend),
      title: displayName,
      subtitle: sectionLabel ??
          (friend.isOnline.value
              ? 'Friend is online and can approve quickly'
              : 'Friend transfer with approval'),
      onTap: () async {
        Get.back();
        await controller.sendFilesToFriendAndRemember(friend);
      },
      trailing: _FavoriteButton(
        isFavorite: isFavorite,
        onPressed: () {
          targetPrefs.toggleFavoriteForFriend(friend);
        },
      ),
    );
  }
}

class _NearbyTargetTile extends StatelessWidget {
  const _NearbyTargetTile({
    required this.peer,
    required this.controller,
  });

  final OfflineNearbyPeer peer;
  final RemoteShareController controller;

  @override
  Widget build(BuildContext context) {
    return _TargetTileShell(
      leading: const CircleAvatar(
        radius: 22,
        backgroundColor: Color(0x1A00B8A9),
        child: Icon(
          Icons.wifi_tethering_rounded,
          color: Color(0xFF00B8A9),
        ),
      ),
      title: peer.displayName,
      subtitle: 'Nearby on the same Wi-Fi or hotspot',
      onTap: () async {
        Get.back();
        await controller.sendSelectedFilesToNearbyPeer(peer);
      },
    );
  }
}
