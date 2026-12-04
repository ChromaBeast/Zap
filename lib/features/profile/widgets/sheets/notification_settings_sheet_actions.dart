// ignore_for_file: invalid_use_of_protected_member

part of 'notification_settings_sheet.dart';

extension _NotificationSettingsSheetActions on _NotificationSettingsSheetState {
  Future<void> _handlePrimaryAction() async {
    final permissionState = _state;
    if (permissionState == null) return;

    setState(() => _isBusy = true);
    try {
      if (permissionState == NotificationPermissionState.denied) {
        final notificationService = Zap.isRegistered<NotificationService>()
            ? Zap.find<NotificationService>()
            : null;
        final result =
            await notificationService?.ensureNotificationPermission() ??
                NotificationPermissionState.denied;
        if (result == NotificationPermissionState.granted &&
            Zap.isRegistered<NotificationService>()) {
          await Zap.find<NotificationService>().refreshToken();
          AppToast.success(AppCopy.text('ui760aaee6'));
        } else {
          AppToast.info(
            AppCopy.text('ui43bcacf1'),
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
        AppCopy.text('uif66eef1d'),
        detail: ErrorFeedbackMapper.toastDetail(e),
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
        NotificationPermissionState.denied =>
          AppCopy.text('uiTurnOnNotifications'),
        NotificationPermissionState.permanentlyDenied =>
          AppCopy.text('uiOpenSystemSettings'),
      };

  void _showFriendOverridesSheet(BuildContext context) {
    final service =
        Zap.isRegistered<FriendsService>() ? Zap.find<FriendsService>() : null;
    final friends =
        service?.friends.toList(growable: false) ?? const <Friend>[];

    _showOverridesSheet(
      context,
      title: AppCopy.text('uid5487daf'),
      emptyMessage: AppCopy.text('ui5c29b1fb'),
      items: friends,
      tileBuilder: (friend) => _OverrideEditorTile(
        title: friend.friendDisplayName.isNotEmpty
            ? friend.friendDisplayName
            : friend.friendEmail,
        subtitle: friend.friendEmail,
        initial: _notifications.friendOverride(friend.friendUserId),
        onChanged: (next) =>
            _notifications.upsertFriendOverride(friend.friendUserId, next),
      ),
    );
  }

  void _showDeviceOverridesSheet(BuildContext context) {
    final service =
        Zap.isRegistered<DeviceService>() ? Zap.find<DeviceService>() : null;
    final devices = service?.myDevices
            .where((device) => device.isInstalledAppDevice)
            .toList(growable: false) ??
        const <DeviceModel>[];

    _showOverridesSheet(
      context,
      title: AppCopy.text('uif998f5a9'),
      emptyMessage: AppCopy.text('uiNoDevicesFound'),
      items: devices,
      tileBuilder: (device) => _OverrideEditorTile(
        title: device.name,
        subtitle: device.os,
        initial: _notifications.deviceOverride(device.id),
        onChanged: (next) =>
            _notifications.upsertDeviceOverride(device.id, next),
      ),
    );
  }

  void _showOverridesSheet<T>(
    BuildContext context, {
    required String title,
    required String emptyMessage,
    required List<T> items,
    required Widget Function(T) tileBuilder,
  }) {
    Zap.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          constraints: BoxConstraints(maxHeight: Zap.height * 0.75),
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          decoration: BoxDecoration(
            color: AppTokens.elevatedSurfaceFor(context),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppTokens.r28),
            ),
          ),
          child: Column(
            children: [
              const BottomSheetDragHandle(),
              AppSheetHeader(title: title),
              const SizedBox(height: 12),
              Expanded(
                child: items.isEmpty
                    ? Center(child: Text(emptyMessage))
                    : ListView.separated(
                        itemCount: items.length,
                        separatorBuilder: (_, __) => Container(
                          height: 1,
                          color: AppTokens.subtleBorderFor(context),
                        ),
                        itemBuilder: (_, index) => tileBuilder(items[index]),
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
