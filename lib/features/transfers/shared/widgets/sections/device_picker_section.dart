import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_device_card.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/app_runtime.dart';

class DevicePickerSection extends StatelessWidget {
  const DevicePickerSection({super.key});

  List<DeviceModel> _orderedDevices(
    List<DeviceModel> devices, {
    required String? ownerUid,
    required SendTargetPreferencesService targetPrefs,
  }) {
    if (devices.isEmpty) return const [];
    final recentDevices = targetPrefs
        .resolveRecents(devices: devices, friends: const <Friend>[])
        .where((item) => item.device != null)
        .map((item) => item.device!)
        .toList(growable: false);
    final recentIds = recentDevices.map((device) => device.id).toSet();
    final remaining = targetPrefs.sortDevices(
      devices.where((device) => !recentIds.contains(device.id)).toList(),
      ownerUid: ownerUid,
    );
    return [...recentDevices, ...remaining];
  }

  @override
  Widget build(BuildContext context) {
    final authService = Zap.maybeFind<AuthService>();
    final friendsService = Zap.maybeFind<FriendsService>();
    final deviceService = Zap.maybeFind<DeviceService>();
    final discovery = Zap.maybeFind<OfflineNearbyService>();
    final nativeDiscovery = Zap.maybeFind<NearbyNativeTransportService>();
    final targetPrefs = Zap.maybeFind<SendTargetPreferencesService>();
    final remoteWorkflow = Zap.maybeFind<RemoteShareWorkflow>();

    if (authService == null ||
        friendsService == null ||
        deviceService == null ||
        discovery == null ||
        nativeDiscovery == null ||
        targetPrefs == null ||
        remoteWorkflow == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final devices = _orderedDevices(
        deviceService.myDevices.where((d) => d.isOnline).toList(),
        ownerUid: authService.currentUser?.uid,
        targetPrefs: targetPrefs,
      );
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

      final nearbyFriendIds =
          peers.map((p) => p.uid).whereType<String>().toSet();
      final friends = sortedFriends
          .where((f) => !nearbyFriendIds.contains(f.friendUserId))
          .toList();

      final allTargets = <_PickerTarget>[];

      for (final peer in peers) {
        final lowerName = peer.displayName.toLowerCase();
        final deviceType = lowerName.contains('windows') ||
                lowerName.contains('mac') ||
                lowerName.contains('pc') ||
                lowerName.contains('laptop') ||
                lowerName.contains('desktop') ||
                lowerName.contains('computer')
            ? 'laptop'
            : 'phone';
        allTargets.add(
          _PickerTarget(
            name: peer.displayName,
            type: deviceType,
            signalStrength: 0.9,
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer),
          ),
        );
      }

      for (final dev in devices) {
        allTargets.add(
          _PickerTarget(
            name: dev.name,
            type: dev.os.toLowerCase().contains('windows') ||
                    dev.os.toLowerCase().contains('mac')
                ? 'laptop'
                : 'phone',
            signalStrength: 0.85,
            onTap: () => remoteWorkflow.pickAndSendToDevice(dev),
            onSendTap: () async {
              final picked = await remoteWorkflow.pickFilesForSend(
                replaceSelection: true,
                allowRecentSuggestions: true,
              );
              if (picked) {
                await remoteWorkflow.sendFilesToDeviceAndRemember(dev);
              }
            },
          ),
        );
      }

      for (final friend in friends) {
        final fName = friend.friendDisplayName.isNotEmpty
            ? friend.friendDisplayName
            : (friend.friendEmail.contains('@')
                ? friend.friendEmail.split('@').first
                : 'Friend');
        allTargets.add(
          _PickerTarget(
            name: fName,
            type: 'phone',
            signalStrength: 0.75,
            initials: fName.characters.first.toUpperCase(),
            onTap: () async {
              final picked = await remoteWorkflow.pickFilesForSend(
                replaceSelection: true,
                allowRecentSuggestions: false,
              );
              if (picked && remoteWorkflow.selectedFiles.isNotEmpty) {
                await remoteWorkflow.sendFilesToFriendAndRemember(friend);
              }
            },
          ),
        );
      }

      if (allTargets.isEmpty) {
        return const SizedBox.shrink();
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZapSectionHeader(
            title: 'Nearby Devices',
            action: 'See All',
            onAction: () {
              // Reserved for the expanded target picker.
            },
          ),
          const SizedBox(height: ZapTokens.space8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space20),
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: allTargets.length,
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final t = allTargets[index];
                final deviceIcon = t.type == 'laptop' ? Icons.laptop_mac : Icons.phone_android;
                return ZapDeviceCard(
                  name: t.name,
                  meta: t.type == 'laptop' ? 'Computer' : 'Phone',
                  deviceIcon: deviceIcon,
                  isReady: true,
                  onTap: t.onTap,
                );
              },
            ),
          ),
        ],
      );
    });
  }
}

class _PickerTarget {
  final String name;
  final String type;
  final double signalStrength;
  final String? initials;
  final VoidCallback onTap;
  final VoidCallback? onSendTap;

  _PickerTarget({
    required this.name,
    required this.type,
    required this.signalStrength,
    this.initials,
    required this.onTap,
    this.onSendTap,
  });
}
