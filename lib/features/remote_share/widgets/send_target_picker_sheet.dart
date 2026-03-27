import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/models/device_model.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/services/auth/auth_service.dart';
import 'package:unishare_app/core/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/core/services/sharing/friends/friends_service.dart';
import 'package:unishare_app/core/services/sharing/targets/send_target_preferences_service.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

Future<void> showSendTargetPickerSheet(
  RemoteShareController controller, {
  required bool allowChangeFiles,
}) {
  final discovery = Get.find<OfflineNearbyService>();
  final friendsService = Get.find<FriendsService>();
  final targetPrefs = Get.find<SendTargetPreferencesService>();
  final currentUid = Get.find<AuthService>().currentUser?.uid;

  return Get.bottomSheet(
    SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.88),
        decoration: BoxDecoration(
          color:
              Get.theme.bottomSheetTheme.backgroundColor ?? Get.theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: Get.theme.dividerColor,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Obx(() {
              final count = controller.selectedFiles.length;
              final primaryName = count == 1
                  ? controller.selectedFiles.first.name
                  : '$count files';
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose a target',
                    style: Get.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    count == 0
                        ? 'Add files, then send to a recent, device, friend, or nearby receiver.'
                        : 'Ready to send $primaryName.',
                    style: Get.textTheme.bodyMedium?.copyWith(
                      color: Get.theme.colorScheme.onSurface
                          .withValues(alpha: 0.68),
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                if (allowChangeFiles)
                  _HeaderActionChip(
                    icon: Icons.add_rounded,
                    label: 'Change Files',
                    onTap: () async {
                      await controller.pickFiles(replaceSelection: true);
                    },
                  ),
                _HeaderActionChip(
                  icon: Icons.tune_rounded,
                  label: 'Advanced Picker',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.fileSelection);
                  },
                ),
                _HeaderActionChip(
                  icon: Icons.qr_code_scanner_rounded,
                  label: 'Scan QR',
                  onTap: () {
                    Get.back();
                    Get.toNamed(AppRoutes.scanQr);
                  },
                ),
              ],
            ),
            const SizedBox(height: 18),
            Expanded(
              child: Obx(() {
                final recents = targetPrefs.resolveRecents(
                  devices: controller.deviceService.myDevices,
                  friends: friendsService.friends,
                );
                final devices = targetPrefs.sortDevices(
                  controller.deviceService.myDevices,
                  ownerUid: currentUid,
                );
                final friends = targetPrefs.sortFriends(friendsService.friends);
                final peers = discovery.nearbyPeers.toList(growable: false);

                if (recents.isEmpty &&
                    devices.isEmpty &&
                    friends.isEmpty &&
                    peers.isEmpty) {
                  return Center(
                    child: Text(
                      'No recent targets yet. Your signed-in devices, friends, and nearby receivers will appear here.',
                      style: Get.textTheme.bodyMedium?.copyWith(
                        color: Get.theme.colorScheme.onSurface
                            .withValues(alpha: 0.62),
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                }

                return ListView(
                  children: [
                    if (recents.isNotEmpty) ...[
                      _SectionHeader(title: 'Recents'),
                      const SizedBox(height: 10),
                      ...recents.map(
                        (target) => _RecentTargetTile(
                          target: target,
                          controller: controller,
                          ownerUid: currentUid,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (devices.isNotEmpty) ...[
                      _SectionHeader(title: 'My Devices'),
                      const SizedBox(height: 10),
                      ...devices.map(
                        (device) => _DeviceTargetTile(
                          device: device,
                          controller: controller,
                          ownerUid: currentUid,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (friends.isNotEmpty) ...[
                      _SectionHeader(title: 'Friends'),
                      const SizedBox(height: 10),
                      ...friends.map(
                        (friend) => _FriendTargetTile(
                          friend: friend,
                          controller: controller,
                        ),
                      ),
                      const SizedBox(height: 18),
                    ],
                    if (peers.isNotEmpty) ...[
                      _SectionHeader(title: 'Nearby'),
                      const SizedBox(height: 10),
                      ...peers.map(
                        (peer) => _NearbyTargetTile(
                          peer: peer,
                          controller: controller,
                        ),
                      ),
                    ],
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    ),
    isScrollControlled: true,
  );
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: Get.textTheme.labelLarge?.copyWith(
        fontWeight: FontWeight.w800,
        color: Get.theme.colorScheme.onSurface.withValues(alpha: 0.74),
      ),
    );
  }
}

class _HeaderActionChip extends StatelessWidget {
  const _HeaderActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: Icon(icon, size: 18),
      label: Text(label),
      onPressed: onTap,
      side: BorderSide(color: Get.theme.dividerColor),
      backgroundColor: Get.theme.cardColor,
      labelStyle:
          Get.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
    );
  }
}

class _TargetTileShell extends StatelessWidget {
  const _TargetTileShell({
    required this.leading,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
  });

  final Widget leading;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            decoration: BoxDecoration(
              color: Get.theme.cardColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Get.theme.dividerColor.withValues(alpha: 0.72),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                children: [
                  leading,
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Get.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: Get.textTheme.bodySmall?.copyWith(
                            color: Get.theme.colorScheme.onSurface
                                .withValues(alpha: 0.62),
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: 10),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FavoriteButton extends StatelessWidget {
  const _FavoriteButton({
    required this.isFavorite,
    required this.onPressed,
  });

  final bool isFavorite;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(
        isFavorite ? Icons.star_rounded : Icons.star_border_rounded,
        color: isFavorite ? const Color(0xFFF6B700) : null,
      ),
      tooltip: isFavorite ? 'Unfavorite target' : 'Favorite target',
      constraints: const BoxConstraints.tightFor(width: 48, height: 48),
    );
  }
}

class _DeviceAvatar extends StatelessWidget {
  const _DeviceAvatar({required this.device});

  final DeviceModel device;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: const Color(0x1A135BEC),
          child: Icon(
            switch (device.os) {
              'android' => Icons.phone_android_rounded,
              'ios' => Icons.phone_iphone_rounded,
              'windows' => Icons.laptop_windows_rounded,
              'macos' => Icons.laptop_mac_rounded,
              'web' => Icons.language_rounded,
              _ => Icons.devices_other_rounded,
            },
            color: const Color(0xFF135BEC),
          ),
        ),
        Positioned(
          right: 1,
          bottom: 1,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: device.isRecentlyActive
                  ? Colors.green
                  : Get.theme.dividerColor,
              shape: BoxShape.circle,
              border: Border.all(color: Get.theme.cardColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

class _FriendAvatar extends StatelessWidget {
  const _FriendAvatar({required this.friend});

  final Friend friend;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const CircleAvatar(
          radius: 22,
          backgroundColor: Color(0x1A135BEC),
          child: Icon(Icons.person_rounded, color: Color(0xFF135BEC)),
        ),
        Positioned(
          right: 1,
          bottom: 1,
          child: Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color:
                  friend.isOnline.value ? Colors.green : Get.theme.dividerColor,
              shape: BoxShape.circle,
              border: Border.all(color: Get.theme.cardColor, width: 2),
            ),
          ),
        ),
      ],
    );
  }
}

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
    final isFavorite = targetPrefs
        .isFavorite(StoredSendTarget.friendIdFor(friend.friendUserId));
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
