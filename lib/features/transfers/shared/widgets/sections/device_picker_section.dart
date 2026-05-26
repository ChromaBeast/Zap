import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/lan_discovery_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/action_buttons_sheet.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/widgets/feedback/app_loading.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

part 'device_picker_section_avatars.dart';
part 'device_picker_section_support.dart';
part 'device_picker_section_tiles.dart';

class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Zap.maybeFind<AuthService>(
      from: 'DevicePickerSection.build.authService',
    );
    final friendsService = Zap.maybeFind<FriendsService>(
      from: 'DevicePickerSection.build.friendsService',
    );
    final deviceService = Zap.maybeFind<DeviceService>(
      from: 'DevicePickerSection.build.deviceService',
    );
    final discovery = Zap.maybeFind<OfflineNearbyService>(
      from: 'DevicePickerSection.build.discovery',
    );
    final nativeDiscovery = Zap.maybeFind<NearbyNativeTransportService>(
      from: 'DevicePickerSection.build.nativeDiscovery',
    );
    final targetPrefs = Zap.maybeFind<SendTargetPreferencesService>(
      from: 'DevicePickerSection.build.targetPrefs',
    );
    final remoteWorkflow = Zap.maybeFind<RemoteShareWorkflow>(
      from: 'DevicePickerSection.build.remoteWorkflow',
    );

    if (authService == null ||
        friendsService == null ||
        deviceService == null ||
        discovery == null ||
        nativeDiscovery == null ||
        targetPrefs == null ||
        remoteWorkflow == null) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: AppLoading(message: 'Preparing your transfer targets...'),
      );
    }

    return AppSignalBuilder(() {
      final devices = _orderedDevices(
        deviceService.myDevices,
        ownerUid: authService.currentUser?.uid,
        targetPrefs: targetPrefs,
      );
      final lanDiscovery = Zap.maybeFind<LanDiscoveryService>(
        from: 'DevicePickerSection.build.lanDiscovery',
      );
      final ownerUid = authService.currentUser?.uid;
      final trustedDevices = <DeviceModel>[];
      final otherDevices = <DeviceModel>[];
      for (final d in devices) {
        try {
          final cached = ownerUid != null && lanDiscovery != null
              ? lanDiscovery.cachedEndpointForDevice(ownerUid, d.id)
              : null;
          if (cached != null) {
            trustedDevices.add(d);
          } else {
            otherDevices.add(d);
          }
        } catch (_) {
          otherDevices.add(d);
        }
      }
      final sortedFriends = targetPrefs.sortFriends(friendsService.friends);
      final deviceIds = devices.map((device) => device.id).toSet();
      final mergedPeers = <String, LocalNearbyPeer>{};
      for (final peer in discovery.nearbyPeers) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }
      for (final peer in nativeDiscovery.nearbyPeers) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }
      final peers = mergedPeers.values
          .where((peer) => !(peer.uid == authService.currentUser?.uid &&
              deviceIds.contains(peer.deviceId)))
          .toList(growable: false);
      final nearbyFriendIds = peers
          .map((peer) => peer.uid)
          .whereType<String>()
          .where((uid) => uid.isNotEmpty)
          .toSet();
      final friends = sortedFriends
          .where((friend) => !nearbyFriendIds.contains(friend.friendUserId))
          .toList(growable: false);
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
            if (peers.isNotEmpty)
              _TargetGridSection(
                title: 'Nearby',
                childCount: peers.length,
                itemBuilder: (context, index) => _NearbyGridItem(
                  peer: peers[index],
                  onTap: () => remoteWorkflow
                      .sendSelectedFilesToNearbyPeer(peers[index]),
                ),
              ),
            if (trustedDevices.isNotEmpty)
              _TargetGridSection(
                title: 'Trusted Devices',
                childCount: trustedDevices.length,
                itemBuilder: (context, index) {
                  final dev = trustedDevices[index];
                  return _DeviceGridItem(
                    device: dev,
                    onTap: () => remoteWorkflow.pickAndSendToDevice(dev),
                    onLongPress: () async {
                      final picked = await remoteWorkflow.pickFilesForSend(
                        replaceSelection: true,
                        allowRecentSuggestions: true,
                      );
                      if (picked) {
                        await remoteWorkflow.sendFilesToDeviceAndRemember(dev);
                      }
                    },
                  );
                },
              ),
            if (otherDevices.isNotEmpty)
              _TargetGridSection(
                title: 'My Devices',
                childCount: otherDevices.length,
                itemBuilder: (context, index) {
                  final dev = otherDevices[index];
                  return _DeviceGridItem(
                    device: dev,
                    onTap: () => remoteWorkflow.pickAndSendToDevice(dev),
                    onLongPress: () async {
                      final picked = await remoteWorkflow.pickFilesForSend(
                        replaceSelection: true,
                        allowRecentSuggestions: true,
                      );
                      if (picked) {
                        await remoteWorkflow.sendFilesToDeviceAndRemember(dev);
                      }
                    },
                  );
                },
              ),
            if (friends.isNotEmpty)
              _TargetGridSection(
                title: 'Contacts',
                childCount: friends.length,
                itemBuilder: (context, index) => _FriendGridItem(
                  friend: friends[index],
                  onTap: () => _pickAndSendToFriend(
                    remoteWorkflow,
                    friends[index],
                  ),
                ),
              ),
          ],
        ],
      );
    });
  }
}
