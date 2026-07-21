part of '../notification_service.dart';

extension NotificationServicePreferences on NotificationService {
  NotificationPreferencesSnapshot get notificationPreferences =>
      _readNotificationPreferencesSafely(storage: _storage);

  bool get requestNotificationAlertsEnabled =>
      notificationPreferences.requestAlertsEnabled;

  bool get transferProgressNotificationAlertsEnabled =>
      notificationPreferences.progressAlertsEnabled;

  bool get transferCompletionNotificationAlertsEnabled =>
      notificationPreferences.completionAlertsEnabled;

  Future<void> updateNotificationPreferences({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? friendOverridesEnabled,
    bool? deviceOverridesEnabled,
    Map<String, NotificationPreferenceOverride>? friendOverrides,
    Map<String, NotificationPreferenceOverride>? deviceOverrides,
    bool clearQuietHours = false,
  }) async {
    final store = NotificationPreferencesStore(storage: _storage);
    final previous = _readNotificationPreferencesSafely(storage: _storage);
    final next = previous.copyWith(
      requestAlertsEnabled: requestAlertsEnabled,
      progressAlertsEnabled: progressAlertsEnabled,
      completionAlertsEnabled: completionAlertsEnabled,
      quietHoursStart: quietHoursStart,
      quietHoursEnd: quietHoursEnd,
      friendOverridesEnabled: friendOverridesEnabled,
      deviceOverridesEnabled: deviceOverridesEnabled,
      friendOverrides: friendOverrides,
      deviceOverrides: deviceOverrides,
      clearQuietHours: clearQuietHours,
    );
    await store.write(next);

    if (previous.requestAlertsEnabled && !next.requestAlertsEnabled) {
      await _cancelPendingRequestNotifications();
    }

    if (previous.progressAlertsEnabled && !next.progressAlertsEnabled) {
      await _cancelTrackedTransferNotifications();
    }
  }

  Future<void> _cancelPendingRequestNotifications() async {
    final keys = _pendingTransferRequestKeys.toList(growable: false);
    for (final key in keys) {
      await _cancelNotificationKey(this, key);
    }
  }

  Future<void> _cancelTrackedTransferNotifications() async {
    final transferIds = _transferNotificationsById.keys.toList(growable: false);
    for (final transferId in transferIds) {
      await cancelTransferNotification(transferId);
    }
  }

  NotificationPreferenceOverride? friendOverride(String friendUserId) {
    final key = friendUserId.trim();
    if (key.isEmpty) return null;
    return notificationPreferences.friendOverrides[key];
  }

  NotificationPreferenceOverride? deviceOverride(String deviceId) {
    final key = deviceId.trim();
    if (key.isEmpty) return null;
    return notificationPreferences.deviceOverrides[key];
  }

  Future<void> upsertFriendOverride(
    String friendUserId,
    NotificationPreferenceOverride override,
  ) async {
    final key = friendUserId.trim();
    if (key.isEmpty) return;
    final current = notificationPreferences;
    final next = Map<String, NotificationPreferenceOverride>.from(
      current.friendOverrides,
    );
    if (override.isEmpty) {
      next.remove(key);
    } else {
      next[key] = override;
    }
    await updateNotificationPreferences(friendOverrides: next);
  }

  Future<void> removeFriendOverride(String friendUserId) async {
    final key = friendUserId.trim();
    if (key.isEmpty) return;
    final current = notificationPreferences;
    if (!current.friendOverrides.containsKey(key)) return;
    final next = Map<String, NotificationPreferenceOverride>.from(
      current.friendOverrides,
    )..remove(key);
    await updateNotificationPreferences(friendOverrides: next);
  }

  Future<void> upsertDeviceOverride(
    String deviceId,
    NotificationPreferenceOverride override,
  ) async {
    final key = deviceId.trim();
    if (key.isEmpty) return;
    final current = notificationPreferences;
    final next = Map<String, NotificationPreferenceOverride>.from(
      current.deviceOverrides,
    );
    if (override.isEmpty) {
      next.remove(key);
    } else {
      next[key] = override;
    }
    await updateNotificationPreferences(deviceOverrides: next);
  }

  Future<void> removeDeviceOverride(String deviceId) async {
    final key = deviceId.trim();
    if (key.isEmpty) return;
    final current = notificationPreferences;
    if (!current.deviceOverrides.containsKey(key)) return;
    final next = Map<String, NotificationPreferenceOverride>.from(
      current.deviceOverrides,
    )..remove(key);
    await updateNotificationPreferences(deviceOverrides: next);
  }
}

bool _shouldDisplayNotificationPayload(
  NotificationPayload? payload,
  NotificationPreferencesSnapshot preferences,
) {
  if (_isWithinQuietHours(preferences)) {
    return false;
  }
  final friendOverride = switch (payload) {
    TransferRequestNotificationPayload(:final senderId)
        when preferences.friendOverridesEnabled &&
            senderId != null &&
            senderId.trim().isNotEmpty =>
      preferences.friendOverrides[senderId.trim()],
    TransferActivityNotificationPayload(:final peerUserId)
        when preferences.friendOverridesEnabled &&
            peerUserId != null &&
            peerUserId.trim().isNotEmpty =>
      preferences.friendOverrides[peerUserId.trim()],
    _ => null,
  };
  final deviceOverride = switch (payload) {
    TransferRequestNotificationPayload(:final senderDeviceId)
        when preferences.deviceOverridesEnabled &&
            senderDeviceId != null &&
            senderDeviceId.trim().isNotEmpty =>
      preferences.deviceOverrides[senderDeviceId.trim()],
    TransferActivityNotificationPayload(:final peerDeviceId)
        when preferences.deviceOverridesEnabled &&
            peerDeviceId != null &&
            peerDeviceId.trim().isNotEmpty =>
      preferences.deviceOverrides[peerDeviceId.trim()],
    _ => null,
  };
  if (payload is TransferRequestNotificationPayload) {
    return _resolveOverrideForCategory(
      baseValue: preferences.requestAlertsEnabled,
      friendOverride: friendOverride?.requestAlertsEnabled,
      deviceOverride: deviceOverride?.requestAlertsEnabled,
    );
  }
  if (payload is TransferActivityNotificationPayload) {
    final base = payload.isComplete
        ? preferences.completionAlertsEnabled
        : preferences.progressAlertsEnabled;
    final friend = payload.isComplete
        ? friendOverride?.completionAlertsEnabled
        : friendOverride?.progressAlertsEnabled;
    final device = payload.isComplete
        ? deviceOverride?.completionAlertsEnabled
        : deviceOverride?.progressAlertsEnabled;
    return _resolveOverrideForCategory(
      baseValue: base,
      friendOverride: friend,
      deviceOverride: device,
    );
  }
  return true;
}

bool _resolveOverrideForCategory({
  required bool baseValue,
  bool? friendOverride,
  bool? deviceOverride,
}) {
  if (deviceOverride != null) return deviceOverride;
  if (friendOverride != null) return friendOverride;
  return baseValue;
}

bool _isWithinQuietHours(NotificationPreferencesSnapshot preferences) {
  final start = _parseQuietHour(preferences.quietHoursStart);
  final end = _parseQuietHour(preferences.quietHoursEnd);
  if (start == null || end == null) return false;

  final now = DateTime.now();
  final minutesNow = now.hour * 60 + now.minute;
  final startMinutes = start.$1 * 60 + start.$2;
  final endMinutes = end.$1 * 60 + end.$2;
  if (startMinutes == endMinutes) return false;

  if (startMinutes < endMinutes) {
    // Same-day window e.g. 09:00–17:00: exclusive end boundary.
    return minutesNow >= startMinutes && minutesNow < endMinutes;
  }
  // Cross-midnight window e.g. 22:00–07:00: exclusive end boundary.
  return minutesNow >= startMinutes || minutesNow < endMinutes;
}

(int, int)? _parseQuietHour(String? value) {
  if (value == null || value.trim().isEmpty) return null;
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final hour = int.tryParse(parts.first);
  final minute = int.tryParse(parts.last);
  if (hour == null || minute == null) return null;
  if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return null;
  return (hour, minute);
}

TransferActivityNotificationPayload? _buildTransferActivityPayload({
  required String? transferId,
  required String? fileName,
  required bool? isDownload,
  required double? progress,
  required bool ongoing,
  required bool showCompleteIcon,
}) {
  final normalizedTransferId = transferId?.trim();
  final normalizedFileName = fileName?.trim();
  if (normalizedTransferId == null ||
      normalizedTransferId.isEmpty ||
      normalizedFileName == null ||
      normalizedFileName.isEmpty) {
    return null;
  }

  final kind =
      showCompleteIcon || (progress != null && progress >= 1.0 && !ongoing)
          ? TransferActivityNotificationKind.complete
          : progress != null
              ? TransferActivityNotificationKind.progress
              : TransferActivityNotificationKind.started;

  return TransferActivityNotificationPayload.fromTransfer(
    transferId: normalizedTransferId,
    fileName: normalizedFileName,
    isDownload: isDownload ?? false,
    kind: kind,
  );
}
