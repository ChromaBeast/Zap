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
            const _SheetHandle(),
            const SizedBox(height: 18),
            Obx(() {
              final count = controller.selectedFiles.length;
              final primaryName = count == 1
                  ? controller.selectedFiles.first.name
                  : '$count files';
              return _SheetTitleBlock(
                title: 'Send To',
                subtitle: count == 0
                    ? 'Pick a device, friend, or nearby receiver.'
                    : 'Tap an avatar to send $primaryName.',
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
                      await controller.pickFilesForSend(
                        replaceSelection: true,
                        allowRecentSuggestions: false,
                      );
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
                final devices = targetPrefs.sortDevices(
                  controller.deviceService.myDevices,
                  ownerUid: currentUid,
                );
                final friends = targetPrefs.sortFriends(friendsService.friends);
                final peers = discovery.nearbyPeers.toList(growable: false);

                if (devices.isEmpty && friends.isEmpty && peers.isEmpty) {
                  return const _EmptyTargetState();
                }

                return CustomScrollView(
                  slivers: [
                    if (devices.isNotEmpty)
                      _TargetGridSection(
                        title: 'My Devices',
                        childCount: devices.length,
                        itemBuilder: (context, index) => _DeviceTargetGridItem(
                          device: devices[index],
                          controller: controller,
                        ),
                      ),
                    if (friends.isNotEmpty)
                      _TargetGridSection(
                        title: 'Friends',
                        childCount: friends.length,
                        itemBuilder: (context, index) => _FriendTargetGridItem(
                          friend: friends[index],
                          controller: controller,
                        ),
                      ),
                    if (peers.isNotEmpty)
                      _TargetGridSection(
                        title: 'Nearby',
                        childCount: peers.length,
                        itemBuilder: (context, index) => _NearbyTargetGridItem(
                          peer: peers[index],
                          controller: controller,
                        ),
                      ),
                    const SliverToBoxAdapter(child: SizedBox(height: 8)),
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
