import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/theme/desktop_platform.dart';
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
import 'package:zap/features/transfers/shared/widgets/common/home_icon_tile.dart';
import 'device_picker_card.dart';
import 'saved_device_removal.dart';
import 'device_picker_targets.dart';
import 'device_picker_empty_card.dart';

/// Nearby devices to offer as recipients. Home and the Send sheet both use
/// this, so a device found on the network appears in the same place in each:
/// once, and not when it is this device or already listed as a saved device.
/// Native discovery only joins in Auto; Internet lists no nearby peers.
List<LocalNearbyPeer> nearbyRecipientPeers({
  required TransferSendMode mode,
  required OfflineNearbyService? discovery,
  required String? currentDeviceId,
  required Set<String> savedDeviceIds,
}) {
  if (mode == TransferSendMode.remote) return const [];
  final native = mode == TransferSendMode.auto
      ? Zap.maybeFind<NearbyNativeTransportService>(logOnFailure: false)
      : null;
  final merged = <String, LocalNearbyPeer>{
    for (final peer in [
      ...?discovery?.nearbyPeers,
      ...?native?.nearbyPeers,
    ])
      '${peer.uid}::${peer.deviceId}': peer,
  };
  return merged.values
      .where((peer) =>
          peer.deviceId != currentDeviceId &&
          !savedDeviceIds.contains(peer.deviceId))
      .toList(growable: false);
}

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

  /// Nearby peers, then saved devices, then friends, as picker cards.
  List<PickerTarget> _pickerTargets(
    BuildContext context, {
    required List<LocalNearbyPeer> peers,
    required List<DeviceModel> devices,
    required List<Friend> friends,
    required TransferSendMode mode,
    required RemoteShareWorkflow remoteWorkflow,
    required DeviceService deviceService,
  }) {
    final allTargets = <PickerTarget>[];

    for (final peer in peers) {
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
    return allTargets;
  }

  @override
  Widget build(BuildContext context) {
    final authService = Zap.maybeFind<AuthService>();
    final friendsService = Zap.maybeFind<FriendsService>();
    final deviceService = Zap.maybeFind<DeviceService>();
    final discovery = Zap.maybeFind<OfflineNearbyService>();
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

      final peers = nearbyRecipientPeers(
        mode: mode,
        discovery: discovery,
        currentDeviceId: deviceService.currentDeviceId,
        savedDeviceIds: deviceIds,
      );

      final nearbyFriendIds =
          peers.map((p) => p.uid).whereType<String>().toSet();
      final friends = sortedFriends
          .where((f) =>
              mode == TransferSendMode.remote ||
              !nearbyFriendIds.contains(f.friendUserId))
          .toList();

      final allTargets = _pickerTargets(
        context,
        peers: peers,
        devices: devices,
        friends: friends,
        mode: mode,
        remoteWorkflow: remoteWorkflow,
        deviceService: deviceService,
      );

      final selector = TransferModeSelector(
          mode: mode,
          onRetryDiscovery: discovery?.startWatchingNearby,
          onChanged: (value) => remoteWorkflow.sendMode.value = value);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (allTargets.isEmpty)
            DevicePickerEmptyCard(
                mode: mode,
                onUseRemote: () =>
                    remoteWorkflow.sendMode.value = TransferSendMode.remote)
          else
            _TargetCardGrid(targets: allTargets, nearbyCount: peers.length),
          const SizedBox(height: AppTokens.space20),
          selector,
        ],
      );
    });
  }
}

const double _desktopCardMinWidth = 320;

/// "Send to" header, with a tinted count of devices found nearby, over a one-
/// or two-column grid of target cards.
class _TargetCardGrid extends StatelessWidget {
  const _TargetCardGrid({required this.targets, required this.nearbyCount});

  final List<PickerTarget> targets;
  final int nearbyCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: AppCopy.text('ui7a1a59cc'),
          trailing: nearbyCount > 0 ? _NearbyCountChip(nearbyCount) : null,
        ),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (context, constraints) {
          var columns = constraints.maxWidth >= 440 ? 2 : 1;
          if (isDesktopTarget) {
            // Desktop sizes columns by card width (>= 320px, room for the Send button) so subtitles
            // stay readable instead of truncating in two cramped columns.
            columns =
                ((constraints.maxWidth + 12) / (_desktopCardMinWidth + 12))
                    .floor()
                    .clamp(1, 4);
          }
          final rowWidth =
              (constraints.maxWidth - (columns - 1) * 12) / columns;
          return Wrap(spacing: 12, runSpacing: 10, children: [
            for (final target in targets)
              SizedBox(
                  width: rowWidth, child: CircularTargetCard(target: target)),
          ]);
        }),
      ],
    );
  }
}

/// Tinted pill on the brand container: the "Nearby" label with a count
/// badge, so no sentence is built from translated words.
class _NearbyCountChip extends StatelessWidget {
  const _NearbyCountChip(this.count);

  final int count;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12, vertical: AppTokens.space4),
      decoration: BoxDecoration(
        color: scheme.secondaryContainer,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text(
          AppCopy.text('ui301a1bca'), // Nearby
          style: AppTokens.bodyMd.copyWith(
            color: scheme.onSecondaryContainer,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Container(
          constraints: const BoxConstraints(minWidth: 20),
          padding: const EdgeInsets.symmetric(horizontal: 6),
          decoration: BoxDecoration(
            color: scheme.onSecondaryContainer,
            borderRadius: BorderRadius.circular(AppTokens.rFull),
          ),
          alignment: Alignment.center,
          child: Text(
            '$count',
            style: AppTokens.bodyMd.copyWith(
              color: scheme.secondaryContainer,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ]),
    );
  }
}
