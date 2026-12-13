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
import 'offline_devices_fold.dart';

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

/// Recipients Home lists inline; "See all" opens the Send sheet for the rest.
const int homeRecipientLimit = 4;

/// Splits [targets] into those listed and the user's own offline devices,
/// which fold under "Show offline devices". Nothing folds when it would
/// leave the list empty.
({List<PickerTarget> shown, List<PickerTarget> folded}) foldOfflineDevices(
    List<PickerTarget> targets) {
  bool folds(PickerTarget target) =>
      target.kind == PickerTargetKind.ownDevice && !target.isOnline;
  final shown = targets.where((target) => !folds(target)).toList();
  if (shown.isEmpty || shown.length == targets.length) {
    return (shown: targets, folded: const []);
  }
  return (shown: shown, folded: targets.where(folds).toList());
}

class DevicePickerSection extends StatefulWidget {
  const DevicePickerSection({super.key});

  @override
  State<DevicePickerSection> createState() => _DevicePickerSectionState();
}

class _DevicePickerSectionState extends State<DevicePickerSection> {
  bool _showOffline = false;

  /// Recently used devices and friends first, then the rest with online
  /// recipients (nearby peers always are) ahead of offline ones. Within each
  /// group the order is nearby, saved devices, friends.
  List<PickerTarget> _pickerTargets(
    BuildContext context, {
    required List<LocalNearbyPeer> peers,
    required List<DeviceModel> devices,
    required List<Friend> friends,
    required TransferSendMode mode,
    required RemoteShareWorkflow remoteWorkflow,
    required DeviceService deviceService,
    required SendTargetPreferencesService targetPrefs,
  }) {
    PickerTarget deviceTarget(DeviceModel device) => DevicePickerTargets.device(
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
        );
    PickerTarget friendTarget(Friend friend) => DevicePickerTargets.friend(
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
        );

    final recents =
        targetPrefs.resolveRecents(devices: devices, friends: friends);
    final recentDeviceIds = {for (final r in recents) r.device?.id};
    final recentFriendIds = {for (final r in recents) r.friend?.friendUserId};
    final rest = [
      for (final peer in peers)
        DevicePickerTargets.nearby(peer,
            onTap: () => remoteWorkflow.sendSelectedFilesToNearbyPeer(peer)),
      for (final device in devices)
        if (!recentDeviceIds.contains(device.id)) deviceTarget(device),
      for (final friend in friends)
        if (!recentFriendIds.contains(friend.friendUserId))
          friendTarget(friend),
    ];
    return [
      for (final r in recents)
        r.device != null ? deviceTarget(r.device!) : friendTarget(r.friend!),
      ...rest.where((target) => target.isOnline),
      ...rest.where((target) => !target.isOnline),
    ];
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

    return AppSignalBuilder(() {
      final mode = remoteWorkflow.sendMode.value;
      final devices = targetPrefs.sortDevices(
        deviceService.myDevices
            .where((d) =>
                d.id != deviceService.currentDeviceId && d.isInstalledAppDevice)
            .toList(),
        ownerUid: authService.currentUser?.uid,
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

      final targets = _pickerTargets(
        context,
        peers: peers,
        devices: devices,
        friends: friends,
        mode: mode,
        remoteWorkflow: remoteWorkflow,
        deviceService: deviceService,
        targetPrefs: targetPrefs,
      );

      final selector = TransferModeSelector(
          mode: mode,
          onRetryDiscovery: discovery?.startWatchingNearby,
          onChanged: (value) => remoteWorkflow.sendMode.value = value);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (targets.isEmpty)
            DevicePickerEmptyCard(
                mode: mode,
                onUseRemote: () =>
                    remoteWorkflow.sendMode.value = TransferSendMode.remote)
          else
            ..._recipientList(targets,
                nearbyCount: peers.length,
                onSeeAll: remoteWorkflow.beginUnifiedSendFlow),
          const SizedBox(height: AppTokens.space20),
          selector,
        ],
      );
    });
  }

  /// Up to [homeRecipientLimit] recipients. Offline own devices fold under
  /// their own line; when "See all" is shown they wait in the Send sheet,
  /// which has the same fold, rather than below recipients Home leaves out.
  List<Widget> _recipientList(
    List<PickerTarget> targets, {
    required int nearbyCount,
    required VoidCallback onSeeAll,
  }) {
    final (:shown, :folded) = foldOfflineDevices(targets);
    final seeAll = shown.length > homeRecipientLimit;
    final fold = folded.isNotEmpty && !seeAll;
    return [
      _TargetCardGrid(
        targets: [
          ...shown.take(homeRecipientLimit),
          if (fold && _showOffline) ...folded,
        ],
        nearbyCount: nearbyCount,
        onSeeAll: seeAll ? onSeeAll : null,
      ),
      if (fold) ...[
        const SizedBox(height: AppTokens.space4),
        OfflineDevicesFold(
          count: folded.length,
          expanded: _showOffline,
          onToggle: () => setState(() => _showOffline = !_showOffline),
        ),
      ],
    ];
  }
}

const double _desktopCardMinWidth = 320;

/// "Send to" header, with a tinted count of devices found nearby and an
/// optional "See all" link, over a one- or two-column grid of target cards.
class _TargetCardGrid extends StatelessWidget {
  const _TargetCardGrid({
    required this.targets,
    required this.nearbyCount,
    this.onSeeAll,
  });

  final List<PickerTarget> targets;
  final int nearbyCount;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        HomeSectionHeader(
          title: AppCopy.text('ui7a1a59cc'),
          trailing: nearbyCount > 0 ? _NearbyCountChip(nearbyCount) : null,
          actionLabel: onSeeAll == null ? null : AppCopy.text('uia475d9f3'),
          onAction: onSeeAll,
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
