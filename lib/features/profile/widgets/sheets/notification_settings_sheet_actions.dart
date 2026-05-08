// ignore_for_file: invalid_use_of_protected_member

part of 'notification_settings_sheet.dart';

extension _NotificationSettingsSheetActions on _NotificationSettingsSheetState {
  Future<void> _handlePrimaryAction() async {
    final permissionState = _state;
    if (permissionState == null) return;

    setState(() => _isBusy = true);
    try {
      if (permissionState == NotificationPermissionState.denied) {
        final notificationService = AppResources.isRegistered<NotificationService>()
            ? AppResources.find<NotificationService>()
            : null;
        final result =
            await notificationService?.ensureNotificationPermission() ??
                NotificationPermissionState.denied;
        if (result == NotificationPermissionState.granted &&
            AppResources.isRegistered<NotificationService>()) {
          await AppResources.find<NotificationService>().refreshToken();
          AppToast.success('Notifications enabled');
        } else {
          AppToast.info(
            'Notifications are still off. You can enable them later in system settings.',
          );
        }
      } else if (permissionState ==
          NotificationPermissionState.permanentlyDenied) {
        await _permissions.openSystemSettings();
      }
      await _loadState();
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _loadState() async {
    final permissionState = await _permissions.getNotificationPermissionState();
    if (!mounted) return;
    setState(() {
      _state = permissionState;
      _preferences = _notifications.notificationPreferences;
      _quietStartController.text = _preferences?.quietHoursStart ?? '';
      _quietEndController.text = _preferences?.quietHoursEnd ?? '';
    });
  }

  Future<void> _updatePreferences({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? friendOverridesEnabled,
    bool? deviceOverridesEnabled,
    bool clearQuietHours = false,
  }) async {
    final preferences = _preferences;
    if (preferences == null || _isBusy) return;

    setState(() => _isBusy = true);
    try {
      await _notifications.updateNotificationPreferences(
        requestAlertsEnabled: requestAlertsEnabled,
        progressAlertsEnabled: progressAlertsEnabled,
        completionAlertsEnabled: completionAlertsEnabled,
        quietHoursStart: quietHoursStart,
        quietHoursEnd: quietHoursEnd,
        friendOverridesEnabled: friendOverridesEnabled,
        deviceOverridesEnabled: deviceOverridesEnabled,
        clearQuietHours: clearQuietHours,
      );
      if (!mounted) return;
      setState(() => _preferences = _notifications.notificationPreferences);
    } catch (e) {
      AppToast.error(
        'Could not save notification preferences',
        detail: e.toString(),
      );
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  String? _actionLabel(NotificationPermissionState state) => switch (state) {
        NotificationPermissionState.notRequired ||
        NotificationPermissionState.granted =>
          null,
        NotificationPermissionState.denied => 'Turn On Notifications',
        NotificationPermissionState.permanentlyDenied => 'Open System Settings',
      };

  void _showFriendOverridesSheet(BuildContext context) {
    final service =
        AppResources.isRegistered<FriendsService>() ? AppResources.find<FriendsService>() : null;
    final friends =
        service?.friends.toList(growable: false) ?? const <Friend>[];

    AppResources.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: AppResources.height * 0.75),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              const Text(
                'Friend Notification Rules',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: friends.isEmpty
                    ? const Center(child: Text('No friends found'))
                    : ListView.separated(
                        itemCount: friends.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final friend = friends[index];
                          return _OverrideEditorTile(
                            title: friend.friendDisplayName.isNotEmpty
                                ? friend.friendDisplayName
                                : friend.friendEmail,
                            subtitle: friend.friendEmail,
                            initial: _notifications
                                .friendOverride(friend.friendUserId),
                            onChanged: (next) =>
                                _notifications.upsertFriendOverride(
                                    friend.friendUserId, next),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }

  void _showDeviceOverridesSheet(BuildContext context) {
    final service =
        AppResources.isRegistered<DeviceService>() ? AppResources.find<DeviceService>() : null;
    final devices =
        service?.myDevices.toList(growable: false) ?? const <DeviceModel>[];

    AppResources.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: AppResources.height * 0.75),
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          ),
          child: Column(
            children: [
              const Text(
                'Device Notification Rules',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: devices.isEmpty
                    ? const Center(child: Text('No devices found'))
                    : ListView.separated(
                        itemCount: devices.length,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final device = devices[index];
                          return _OverrideEditorTile(
                            title: device.name,
                            subtitle: device.os,
                            initial: _notifications.deviceOverride(device.id),
                            onChanged: (next) => _notifications
                                .upsertDeviceOverride(device.id, next),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
