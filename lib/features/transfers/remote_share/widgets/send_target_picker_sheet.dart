import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_card.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/transfers/shared/widgets/sections/saved_device_removal.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_targets.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/widgets/sections/transfer_mode_selector.dart';
import 'package:zap/features/transfers/shared/widgets/sections/device_picker_empty_card.dart';

part 'send_target_picker_sheet_tiles.dart';
part 'send_target_picker_sheet_target_tiles.dart';

Future<void> showSendTargetPickerSheet(
  RemoteShareWorkflow controller, {
  required bool allowChangeFiles,
}) {
  final discovery = Zap.find<OfflineNearbyService>();
  final friendsService = Zap.find<FriendsService>();
  final targetPrefs = Zap.find<SendTargetPreferencesService>();
  final currentUid = Zap.find<AuthService>().currentUser?.uid;

  final query = ''.signal;

  return Zap.bottomSheet(
    Builder(
        builder: (context) => Padding(
            padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(context).bottom),
            child: SafeArea(
              top: false,
              child: Container(
                constraints: BoxConstraints(maxHeight: Zap.height * 0.85),
                decoration: BoxDecoration(
                  color: Zap.theme.bottomSheetTheme.backgroundColor ??
                      Zap.theme.cardColor,
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                        child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const BottomSheetDragHandle(),
                        AppSignalBuilder(() {
                          final count = controller.selectedFiles.length;
                          final primaryName = count == 1
                              ? controller.selectedFiles.first.name
                              : '$count files';
                          return _SheetTitleBlock(
                            title: AppCopy.text('ui7a1a59cc'),
                            subtitle: count == 0
                                ? AppCopy.text('ui792e2160')
                                : AppCopy.text(
                                    'ui31d6d95d', [(primaryName).toString()]),
                          );
                        }),
                        const SizedBox(height: 14),
                        AppSignalBuilder(() => TransferModeSelector(
                              mode: controller.sendMode.value,
                              onRetryDiscovery: discovery.startWatchingNearby,
                              onChanged: (value) =>
                                  controller.sendMode.value = value,
                            )),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            if (allowChangeFiles)
                              _HeaderActionChip(
                                icon: LucideIcons.plus,
                                label: AppCopy.text('uic627bfbe'),
                                onTap: () async {
                                  await controller.pickFilesForSend(
                                    replaceSelection: true,
                                    allowRecentSuggestions: false,
                                  );
                                },
                              ),
                            _HeaderActionChip(
                              icon: LucideIcons.scan_line,
                              label: AppCopy.text('ui334aaf1b'),
                              onTap: () {
                                Zap.back();
                                Zap.toNamed(AppRoutes.scanQr);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        TextField(
                          onChanged: (value) => query.value = value,
                          decoration: InputDecoration(
                            labelText: AppCopy.text('ui95bc003f'),
                            prefixIcon: const Icon(LucideIcons.search),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                      ],
                    )),
                    AppSignalBuilder(() {
                      final devices = targetPrefs.sortDevices(
                        controller.deviceService.myDevices
                            .where((device) =>
                                device.id !=
                                    controller.deviceService.currentDeviceId &&
                                device.isInstalledAppDevice)
                            .toList(),
                        ownerUid: currentUid,
                      );
                      final friends =
                          targetPrefs.sortFriends(friendsService.friends);
                      final peers =
                          controller.sendMode.value == TransferSendMode.remote
                              ? <OfflineNearbyPeer>[]
                              : discovery.nearbyPeers.toList(growable: false);
                      final filteredDevices = _filterByQuery(
                        devices,
                        query: query.value,
                        titleFor: (device) => '${device.name} ${device.os}',
                      );
                      final filteredFriends = _filterByQuery(
                        friends,
                        query: query.value,
                        titleFor: (friend) =>
                            '${friend.friendDisplayName} ${friend.friendEmail}',
                      );
                      final filteredPeers = _filterByQuery(
                        peers,
                        query: query.value,
                        titleFor: (peer) => peer.displayName,
                      );

                      if (filteredDevices.isEmpty &&
                          filteredFriends.isEmpty &&
                          filteredPeers.isEmpty) {
                        return SliverToBoxAdapter(
                            child: DevicePickerEmptyCard(
                                mode: controller.sendMode.value));
                      }

                      return SliverMainAxisGroup(
                        slivers: [
                          if (filteredPeers.isNotEmpty)
                            _TargetGridSection(
                              title: AppCopy.text('ui301a1bca'),
                              childCount: filteredPeers.length,
                              itemBuilder: (context, index) =>
                                  _NearbyTargetGridItem(
                                peer: filteredPeers[index],
                                controller: controller,
                              ),
                            ),
                          if (filteredFriends.isNotEmpty)
                            _TargetGridSection(
                              title: AppCopy.text('ui63cc7b7a'),
                              childCount: filteredFriends.length,
                              itemBuilder: (context, index) =>
                                  _FriendTargetGridItem(
                                friend: filteredFriends[index],
                                controller: controller,
                              ),
                            ),
                          if (filteredDevices.isNotEmpty)
                            _RemoteDeviceListSection(
                              devices: filteredDevices,
                              controller: controller,
                            ),
                          const SliverToBoxAdapter(child: SizedBox(height: 32)),
                        ],
                      );
                    }),
                  ],
                ),
              ),
            ))),
    isScrollControlled: true,
  );
}

List<T> _filterByQuery<T>(
  List<T> source, {
  required String query,
  required String Function(T item) titleFor,
}) {
  final q = query.trim().toLowerCase();
  if (q.isEmpty) return source;
  return source
      .where((item) => titleFor(item).toLowerCase().contains(q))
      .toList(growable: false);
}

Future<void> _sendToPickedTarget(
  RemoteShareWorkflow controller,
  Future<void> Function() send,
) async {
  Zap.back();
  if (controller.selectedFiles.isEmpty) {
    final picked = await controller.pickFilesForSend(
      replaceSelection: true,
      allowRecentSuggestions: false,
    );
    if (!picked || controller.selectedFiles.isEmpty) return;
  }
  await send();
}
