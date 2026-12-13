// ignore_for_file: invalid_use_of_protected_member

part of 'notification_settings_sheet.dart';

/// Quiet hours a user gets when switching them on: 22:00–07:00.
const _defaultQuietStart = TimeOfDay(hour: 22, minute: 0);
const _defaultQuietEnd = TimeOfDay(hour: 7, minute: 0);

extension _NotificationSettingsSheetActions on _NotificationSettingsSheetState {
  Future<void> _handlePrimaryAction() async {
    final permissionState = _state;
    if (permissionState == null) return;

    setState(() => _isBusy = true);
    try {
      if (permissionState == NotificationPermissionState.denied) {
        final result = await _notifications.ensureNotificationPermission();
        if (result == NotificationPermissionState.granted) {
          await _notifications.refreshToken();
          AppToast.success(AppCopy.text('ui760aaee6'));
        } else {
          AppToast.info(AppCopy.text('ui43bcacf1'));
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
    });
  }

  Future<void> _updatePreferences({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool clearQuietHours = false,
  }) async {
    if (_preferences == null || _isBusy) return;

    setState(() => _isBusy = true);
    try {
      await _notifications.updateNotificationPreferences(
        requestAlertsEnabled: requestAlertsEnabled,
        progressAlertsEnabled: progressAlertsEnabled,
        completionAlertsEnabled: completionAlertsEnabled,
        quietHoursStart: quietHoursStart,
        quietHoursEnd: quietHoursEnd,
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

  Future<void> _setFeedback({bool? sounds, bool? haptics}) async {
    final feedback = ref.read(feedbackSettingsProvider);
    if (sounds != null) await feedback.setSoundsEnabled(sounds);
    if (haptics != null) await feedback.setHapticsEnabled(haptics);
    if (mounted) setState(() {});
  }

  Future<void> _setQuietHoursEnabled(bool enabled) => enabled
      ? _updatePreferences(
          quietHoursStart: encodeQuietHoursTime(_defaultQuietStart),
          quietHoursEnd: encodeQuietHoursTime(_defaultQuietEnd),
        )
      : _updatePreferences(clearQuietHours: true);

  Future<void> _pickQuietTime({required bool start}) async {
    final preferences = _preferences;
    if (preferences == null || _isBusy) return;
    final current = start
        ? parseQuietHoursTime(preferences.quietHoursStart) ?? _defaultQuietStart
        : parseQuietHoursTime(preferences.quietHoursEnd) ?? _defaultQuietEnd;
    final picked = await showTimePicker(
      context: context,
      initialTime: current,
      helpText: AppCopy.text(start ? 'uiQuietHoursStarts' : 'uiQuietHoursEnds'),
    );
    if (picked == null || picked == current || !mounted) return;
    final encoded = encodeQuietHoursTime(picked);
    // Write both ends so a half-set window never stays stored.
    await _updatePreferences(
      quietHoursStart: start
          ? encoded
          : (preferences.quietHoursStart ??
              encodeQuietHoursTime(_defaultQuietStart)),
      quietHoursEnd: start
          ? (preferences.quietHoursEnd ??
              encodeQuietHoursTime(_defaultQuietEnd))
          : encoded,
    );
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
}
