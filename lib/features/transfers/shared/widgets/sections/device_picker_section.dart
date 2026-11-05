import 'package:zap/l10n/app_copy.dart';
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
import 'saved_device_removal.dart';
import 'device_picker_targets.dart';
import 'device_picker_empty_card.dart';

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
            .where((d) =>
                d.id != deviceService.currentDeviceId && d.isInstalledAppDevice)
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

      for (final peer in mode == TransferSendMode.remote
          ? const <LocalNearbyPeer>[]
          : peers) {
        allTargets.add(DevicePickerTargets.nearby(peer,
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer)));
      }
      for (final device in devices) {
        allTargets.add(DevicePickerTargets.device(
          device,
          mode: mode,
          sameLocalNetwork: device.isRecentlyActive &&
              mode != TransferSendMode.remote &&
              deviceService.isLikelySameLocalNetwork(device),
          onTap: () => remoteWorkflow.pickAndSendToDevice(device),
          onRemoveTap: () => confirmSavedDeviceRemoval(
            context,
            device: device,
            remove: () => deviceService.removeDeviceById(device.id),
          ),
        ));
      }
      for (final friend in friends) {
        allTargets.add(DevicePickerTargets.friend(
          friend,
          mode: mode,
          onTap: () async {
            final picked = await remoteWorkflow.pickFilesForSend(
              replaceSelection: true,
              allowRecentSuggestions: false,
            );
            if (picked && remoteWorkflow.selectedFiles.isNotEmpty) {
              await remoteWorkflow.sendFilesToFriendAndRemember(friend);
            }
          },
        ));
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
            const SizedBox(height: AppTokens.space20),
            if (allTargets.isEmpty)
              DevicePickerEmptyCard(
                  mode: mode,
                  onUseRemote: () =>
                      remoteWorkflow.sendMode.value = TransferSendMode.remote)
            else ...[
              Text(AppCopy.text('ui7a1a59cc'),
                  style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: AppTokens.space12),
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
