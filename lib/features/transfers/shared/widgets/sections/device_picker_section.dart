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
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'transfer_mode_selector.dart';
import 'device_picker_card.dart';
import 'device_picker_empty_card.dart';
import 'saved_device_removal.dart';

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
        targetPrefs == null ||
        remoteWorkflow == null) {
      return const SizedBox.shrink();
    }

    final currentUser = authService.currentUser;

    return AppSignalBuilder(() {
      final mode = remoteWorkflow.sendMode.value;
      final devices = _orderedDevices(
        deviceService.myDevices
            .where((d) => d.id != deviceService.currentDeviceId)
            .toList(),
        ownerUid: currentUser?.uid,
        targetPrefs: targetPrefs,
      );
      final sortedFriends = targetPrefs.sortFriends(friendsService.friends);
      final deviceIds = devices.map((device) => device.id).toSet();

      final mergedPeers = <String, LocalNearbyPeer>{};
      for (final peer in discovery?.nearbyPeers ?? const <LocalNearbyPeer>[]) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }
      for (final peer in mode == TransferSendMode.auto
          ? nativeDiscovery?.nearbyPeers ?? const <LocalNearbyPeer>[]
          : const <LocalNearbyPeer>[]) {
        mergedPeers['${peer.uid}::${peer.deviceId}'] = peer;
      }

      final peers = mergedPeers.values
          .where((peer) =>
              peer.deviceId != deviceService.currentDeviceId &&
              !deviceIds.contains(peer.deviceId))
          .toList(growable: false);

      final nearbyFriendIds =
          peers.map((p) => p.uid).whereType<String>().toSet();
      final friends = sortedFriends
          .where((f) =>
              mode == TransferSendMode.remote ||
              !nearbyFriendIds.contains(f.friendUserId))
          .toList();

      final allTargets = <PickerTarget>[];

      // 1. Nearby Subnet / Local Hotspot Peers
      for (final peer in mode == TransferSendMode.remote
          ? const <LocalNearbyPeer>[]
          : peers) {
        final lowerName = peer.displayName.toLowerCase();
        final deviceType = lowerName.contains('windows') ||
                lowerName.contains('mac') ||
                lowerName.contains('pc') ||
                lowerName.contains('laptop')
            ? 'laptop'
            : 'phone';
        allTargets.add(
          PickerTarget(
            name: peer.displayName,
            type: deviceType,
            kind: PickerTargetKind.nearby,
            initials: peer.displayName.isNotEmpty
                ? peer.displayName.characters.first.toUpperCase()
                : null,
            isOnline: true,
            connectionLabel: peer.address.isNotEmpty
                ? 'Local connection available'
                : 'Nearby connection',
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer),
          ),
        );
      }

      // 2. User's Own Signed-in Devices (with User DP + Device Badge)
      for (final dev in devices) {
        allTargets.add(
          PickerTarget(
            name: dev.name,
            type: dev.os.toLowerCase().contains('windows') ||
                    dev.os.toLowerCase().contains('mac')
                ? 'laptop'
                : 'phone',
            kind: PickerTargetKind.ownDevice,
            imageUrl: currentUser?.photoURL,
            initials: currentUser?.displayName?.isNotEmpty == true
                ? currentUser!.displayName!.characters.first.toUpperCase()
                : 'Me',
            isOwnDevice: true,
            isOnline: dev.isOnline,
            connectionLabel: !dev.isOnline
                ? 'Offline · Open Zap on this device'
                : mode != TransferSendMode.remote &&
                        deviceService.isLikelySameLocalNetwork(dev)
                    ? 'Same Wi-Fi · Check connection'
                    : mode == TransferSendMode.local
                        ? 'Local connection needs discovery'
                        : 'Internet · Available',
            onTap: () => remoteWorkflow.pickAndSendToDevice(dev),
            onRemoveTap: () => confirmSavedDeviceRemoval(
              context,
              device: dev,
              remove: () => deviceService.removeDeviceById(
                dev.id,
                expectedUserId: currentUser?.uid,
              ),
            ),
          ),
        );
      }

      // 3. Authenticated Friends (with Profile DP)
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
            kind: PickerTargetKind.friend,
            imageUrl: friend.photoUrl,
            initials: fName.characters.first.toUpperCase(),
            isOnline: friend.isOnline.value,
            connectionLabel: mode == TransferSendMode.local
                ? 'Local connection needs discovery'
                : friend.isOnline.value
                    ? 'Internet · Available'
                    : 'Offline · Invite to connect',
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

      return AppCard(
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TransferModeSelector(
                mode: mode,
                onRetryDiscovery: discovery?.startWatchingNearby,
                onChanged: (value) => remoteWorkflow.sendMode.value = value),
            const SizedBox(height: 20),
            if (allTargets.isEmpty)
              DevicePickerEmptyCard(mode: mode)
            else ...[
              Text('Send to',
                  style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              LayoutBuilder(builder: (context, constraints) {
                final columns = constraints.maxWidth >= 640 ? 2 : 1;
                final rowWidth =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(spacing: 12, runSpacing: 12, children: [
                  for (final target in allTargets)
                    SizedBox(
                        width: rowWidth,
                        child: CircularTargetCard(target: target)),
                ]);
              }),
            ],
          ],
        ),
      );
    });
  }
}
