import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/friends/models/friend_model.dart';
import 'package:unishare_app/features/friends/services/friends/friends_service.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/action_buttons_sheet.dart';
import 'package:unishare_app/shared/models/device_model.dart';
import 'package:unishare_app/shared/services/device/device_service.dart';
import 'package:unishare_app/shared/widgets/feedback/app_loading.dart';
import 'package:unishare_app/shared/widgets/feedback/empty_state_widget.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

part 'device_picker_section_avatars.dart';
part 'device_picker_section_support.dart';
part 'device_picker_section_tiles.dart';

class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    final friendsService = Get.find<FriendsService>();
    final deviceService = Get.find<DeviceService>();
    final discovery = Get.find<OfflineNearbyService>();
    final remoteCtrl = Get.find<RemoteShareController>();
    final targetPrefs = Get.find<SendTargetPreferencesService>();

    return Obx(() {
      final devices = _orderedDevices(
        deviceService.myDevices,
        ownerUid: authService.currentUser?.uid,
        targetPrefs: targetPrefs,
      );
      final friends = targetPrefs.sortFriends(friendsService.friends);
      final peers = discovery.nearbyPeers.toList(growable: false);
      final isEmpty = devices.isEmpty && friends.isEmpty && peers.isEmpty;
      final availability = discovery.availability.value;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (deviceService.isLoading && isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: AppLoading(message: 'Syncing your devices...'),
            )
          else if (isEmpty && !availability.isReady)
            EmptyStateWidget(
              title: nearbyAvailabilityTitle(
                availability,
                isDiscoverable: false,
              ),
              message: nearbyAvailabilitySubtitle(
                availability,
                isDiscoverable: false,
              ),
              icon: Icons.wifi_tethering_rounded,
              actionLabel: nearbyAvailabilityActionLabel(
                availability,
                isDiscoverable: false,
              ),
              onAction: () => showReceiveOptionsSheet(discovery),
            )
          else if (isEmpty)
            const _EmptyTargetState(
              message:
                  'No devices, friends, or nearby receivers are ready yet.',
            )
          else ...[
            if (devices.isNotEmpty)
              _TargetGridSection(
                title: 'My Devices',
                childCount: devices.length,
                itemBuilder: (context, index) => _DeviceGridItem(
                  device: devices[index],
                  onTap: () => remoteCtrl.pickAndSendToDevice(devices[index]),
                ),
              ),
            if (friends.isNotEmpty)
              _TargetGridSection(
                title: 'Friends',
                childCount: friends.length,
                itemBuilder: (context, index) => _FriendGridItem(
                  friend: friends[index],
                  onTap: () => _pickAndSendToFriend(remoteCtrl, friends[index]),
                ),
              ),
            if (peers.isNotEmpty)
              _TargetGridSection(
                title: 'Nearby',
                childCount: peers.length,
                itemBuilder: (context, index) => _NearbyGridItem(
                  peer: peers[index],
                  onTap: () =>
                      remoteCtrl.sendSelectedFilesToNearbyPeer(peers[index]),
                ),
              ),
          ],
        ],
      );
    });
  }
}
