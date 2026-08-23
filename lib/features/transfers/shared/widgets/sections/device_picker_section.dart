import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart'
    show AppWidthSize, appWidthSizeFor;
import 'device_picker_card.dart';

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

  static Widget _sectionHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
      child: Text(
        'Send To',
        style: AppTokens.titleMd.copyWith(
          color: AppTokens.textFor(context),
          fontWeight: FontWeight.w900,
        ),
      ),
    );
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
        targetPrefs == null ||
        remoteWorkflow == null) {
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return AppSignalBuilder(() {
      final devices = _orderedDevices(
        deviceService.myDevices.where((d) => d.isOnline).toList(),
        ownerUid: authService.currentUser?.uid,
        targetPrefs: targetPrefs,
      );
      final sortedFriends = targetPrefs.sortFriends(friendsService.friends);
      final deviceIds = devices.map((device) => device.id).toSet();

      final mergedPeers = <String, LocalNearbyPeer>{};
      for (final peer
          in discovery?.nearbyPeers ?? const <LocalNearbyPeer>[]) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }
      for (final peer
          in nativeDiscovery?.nearbyPeers ?? const <LocalNearbyPeer>[]) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }

      final peers = mergedPeers.values
          .where((peer) => peer.deviceId != deviceService.currentDeviceId &&
              !deviceIds.contains(peer.deviceId))
          .toList(growable: false);

      final nearbyFriendIds = peers.map((p) => p.uid).whereType<String>().toSet();
      final friends = sortedFriends
          .where((f) => !nearbyFriendIds.contains(f.friendUserId))
          .toList();

      final allTargets = <PickerTarget>[];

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
          PickerTarget(
            name: peer.displayName,
            type: deviceType,
            // Nearby peers are same-network by definition.
            directReady: true,
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer),
          ),
        );
      }

      for (final dev in devices) {
        final directReady =
            dev.lanDirectEnabled && deviceService.isLikelySameLocalNetwork(dev);
        allTargets.add(
          PickerTarget(
            name: dev.name,
            type: dev.os.toLowerCase().contains('windows') ||
                    dev.os.toLowerCase().contains('mac')
                ? 'laptop'
                : 'phone',
            isOwnDevice: true,
            directReady: directReady,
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
          PickerTarget(
            name: fName,
            type: 'phone',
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
        return AppGlassCard(
          blur: 20,
          opacity: isDark ? 0.45 : 0.65,
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _sectionHeader(context),
              Text(
                'Connect a device or add a friend',
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
              ),
            ],
          ),
        );
      }

      return AppGlassCard(
        blur: 20,
        opacity: isDark ? 0.45 : 0.65,
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader(context),
            LayoutBuilder(
              builder: (context, constraints) {
                // Cards are fixed-width (76px) by design; on medium+ windows
                // let them wrap into multiple rows instead of one long
                // horizontal strip.
                final wide =
                    appWidthSizeFor(constraints.maxWidth) != AppWidthSize.compact;
                if (wide) {
                  return Wrap(
                    spacing: 16,
                    runSpacing: 12,
                    children: allTargets
                        .map((target) => CircularTargetCard(target: target))
                        .toList(),
                  );
                }
                return SizedBox(
                  height: 104,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: EdgeInsets.zero,
                    physics: const BouncingScrollPhysics(),
                    itemCount: allTargets.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 16),
                    itemBuilder: (context, index) {
                      return CircularTargetCard(target: allTargets[index]);
                    },
                  ),
                );
              },
            ),
          ],
        ),
      );
    });
  }
}
