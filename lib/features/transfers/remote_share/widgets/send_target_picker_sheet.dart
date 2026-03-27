import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:unishare_app/shared/models/device_model.dart';

part 'send_target_picker_sheet_tiles.dart';
part 'send_target_picker_sheet_avatars.dart';
part 'send_target_picker_sheet_target_tiles.dart';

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
                      color:
                          Get.theme.colorScheme.onSurface.withValues(alpha: 0.68),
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
                      await controller.pickFilesForSend(replaceSelection: true);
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
