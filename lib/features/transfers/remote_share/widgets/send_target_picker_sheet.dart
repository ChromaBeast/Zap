import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_target_preferences_service.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/models/device_model.dart';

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
  final presets = Get.find<SendSchedulePresetService>();
  final currentUid = Get.find<AuthService>().currentUser?.uid;

  final query = ''.obs;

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
                _HeaderActionChip(
                  icon: Icons.star_rounded,
                  label: 'Presets',
                  onTap: () => _showPresetsSheet(
                    controller: controller,
                    presets: presets,
                    friendsService: friendsService,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Obx(
              () => TextField(
                onChanged: (value) => query.value = value,
                decoration: InputDecoration(
                  hintText: 'Search recipients',
                  prefixIcon: const Icon(Icons.search_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Obx(() {
                final devices = targetPrefs.sortDevices(
                  controller.deviceService.myDevices,
                  ownerUid: currentUid,
                );
                final friends = targetPrefs.sortFriends(friendsService.friends);
                final peers = discovery.nearbyPeers.toList(growable: false);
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

                final recent = _resolveRecentTargets(
                  targetPrefs,
                  devices: devices,
                  friends: friends,
                );

                if (filteredDevices.isEmpty &&
                    filteredFriends.isEmpty &&
                    filteredPeers.isEmpty &&
                    recent.isEmpty) {
                  return const _EmptyTargetState();
                }

                return CustomScrollView(
                  slivers: [
                    if (recent.isNotEmpty)
                      _TargetGridSection(
                        title: 'Recent Recipients',
                        childCount: recent.length,
                        itemBuilder: (context, index) => recent[index],
                      ),
                    if (filteredDevices.isNotEmpty)
                      _TargetGridSection(
                        title: 'My Devices',
                        childCount: filteredDevices.length,
                        itemBuilder: (context, index) => _DeviceTargetGridItem(
                          device: filteredDevices[index],
                          controller: controller,
                        ),
                      ),
                    if (filteredFriends.isNotEmpty)
                      _TargetGridSection(
                        title: 'Friends',
                        childCount: filteredFriends.length,
                        itemBuilder: (context, index) => _FriendTargetGridItem(
                          friend: filteredFriends[index],
                          controller: controller,
                        ),
                      ),
                    if (filteredPeers.isNotEmpty)
                      _TargetGridSection(
                        title: 'Nearby',
                        childCount: filteredPeers.length,
                        itemBuilder: (context, index) => _NearbyTargetGridItem(
                          peer: filteredPeers[index],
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

List<Widget> _resolveRecentTargets(
  SendTargetPreferencesService prefs, {
  required List<DeviceModel> devices,
  required List<Friend> friends,
}) {
  final widgets = <Widget>[];
  final deviceById = {for (final device in devices) device.id: device};
  final friendByUserId = {
    for (final friend in friends) friend.friendUserId: friend,
  };

  for (final target in prefs.recentTargets) {
    if (target.isDevice && target.deviceId != null) {
      final device = deviceById[target.deviceId];
      if (device != null) {
        widgets.add(
          _DeviceTargetGridItem(
            device: device,
            controller: Get.find<RemoteShareController>(),
          ),
        );
      }
      continue;
    }
    if (target.isFriend && target.userId != null) {
      final friend = friendByUserId[target.userId!];
      if (friend != null) {
        widgets.add(
          _FriendTargetGridItem(
            friend: friend,
            controller: Get.find<RemoteShareController>(),
          ),
        );
      }
    }
  }
  return widgets;
}

void _showPresetsSheet({
  required RemoteShareController controller,
  required SendSchedulePresetService presets,
  required FriendsService friendsService,
}) {
  Get.bottomSheet(
    SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Get.height * 0.7),
        decoration: BoxDecoration(
          color: Get.theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(16),
        child: Obx(() {
          if (presets.presets.isEmpty) {
            return const SizedBox(
              height: 140,
              child: Center(child: Text('No target presets yet')),
            );
          }
          return ListView.separated(
            itemCount: presets.presets.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final preset = presets.presets[index];
              return ListTile(
                title: Text(preset.label),
                subtitle: Text(preset.targetDeviceId == null
                    ? 'Friend preset'
                    : 'Device preset'),
                onTap: () async {
                  final devices = controller.deviceService.myDevices;
                  if (preset.targetDeviceId != null) {
                    final device = devices.firstWhereOrNull(
                      (item) => item.id == preset.targetDeviceId,
                    );
                    if (device != null) {
                      await controller.sendFilesToDeviceAndRemember(device);
                      Get.back();
                      return;
                    }
                  }
                  final friend = friendsService.friends.firstWhereOrNull(
                    (item) => item.friendUserId == preset.targetUserId,
                  );
                  if (friend != null) {
                    await controller.sendSelectedFilesToFriend(
                      friend.friendUserId,
                      friend.friendDisplayName,
                    );
                    Get.back();
                    return;
                  }
                  AppToast.info('Preset target is currently unavailable');
                },
                trailing: IconButton(
                  tooltip: 'Preset actions',
                  icon: const Icon(Icons.more_vert_rounded),
                  onPressed: () => _showPresetActions(
                    preset: preset,
                    presets: presets,
                  ),
                ),
              );
            },
          );
        }),
      ),
    ),
    isScrollControlled: true,
  );
}

void _showPresetActions({
  required SendTargetPreset preset,
  required SendSchedulePresetService presets,
}) {
  Get.bottomSheet(
    SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: Get.theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Rename preset'),
              onTap: () async {
                Get.back();
                final name = await _promptPresetName(preset.label);
                if (name == null) return;
                presets.renamePreset(preset.id, name);
                AppToast.success('Preset renamed');
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded),
              title: const Text('Delete preset'),
              onTap: () {
                presets.removePreset(preset.id);
                Get.back();
              },
            ),
          ],
        ),
      ),
    ),
  );
}

Future<String?> _promptPresetName(String initial) async {
  final controller = TextEditingController(text: initial);
  return showDialog<String>(
    context: Get.context!,
    builder: (context) => AlertDialog(
      title: const Text('Rename Preset'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: 'Preset name',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(controller.text.trim()),
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
