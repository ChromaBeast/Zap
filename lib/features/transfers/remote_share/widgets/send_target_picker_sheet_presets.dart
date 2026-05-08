part of 'send_target_picker_sheet.dart';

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
            controller: AppResources.find<RemoteShareWorkflow>(),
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
            controller: AppResources.find<RemoteShareWorkflow>(),
          ),
        );
      }
    }
  }
  return widgets;
}

void _showPresetsSheet({
  required RemoteShareWorkflow controller,
  required SendSchedulePresetService presets,
  required FriendsService friendsService,
}) {
  AppResources.bottomSheet(
    SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: AppResources.height * 0.7),
        decoration: BoxDecoration(
          color: AppResources.theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(16),
        child: AppSignalBuilder(() {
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
                      AppResources.back();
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
                    AppResources.back();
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
  AppResources.bottomSheet(
    SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: AppResources.theme.cardColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.edit_rounded),
              title: const Text('Rename preset'),
              onTap: () async {
                AppResources.back();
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
                AppResources.back();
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
  try {
    return await showDialog<String>(
      context: AppResources.context!,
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
  } finally {
    controller.dispose();
  }
}
