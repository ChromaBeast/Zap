part of '../notification_service.dart';

const _notificationRequestAlertsKey = 'notification.requestAlertsEnabled';
const _notificationProgressAlertsKey = 'notification.progressAlertsEnabled';
const _notificationCompletionAlertsKey = 'notification.completionAlertsEnabled';
const _notificationQuietStartKey = 'notification.quietHoursStart';
const _notificationQuietEndKey = 'notification.quietHoursEnd';
const _notificationFriendOverridesKey = 'notification.friendOverridesEnabled';
const _notificationDeviceOverridesKey = 'notification.deviceOverridesEnabled';

class NotificationPreferencesSnapshot {
  const NotificationPreferencesSnapshot({
    required this.requestAlertsEnabled,
    required this.progressAlertsEnabled,
    required this.completionAlertsEnabled,
    this.quietHoursStart,
    this.quietHoursEnd,
    this.friendOverridesEnabled = false,
    this.deviceOverridesEnabled = false,
  });

  final bool requestAlertsEnabled;
  final bool progressAlertsEnabled;
  final bool completionAlertsEnabled;
  final String? quietHoursStart;
  final String? quietHoursEnd;
  final bool friendOverridesEnabled;
  final bool deviceOverridesEnabled;

  bool get anyEnabled =>
      requestAlertsEnabled || progressAlertsEnabled || completionAlertsEnabled;

  NotificationPreferencesSnapshot copyWith({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
    String? quietHoursStart,
    String? quietHoursEnd,
    bool? friendOverridesEnabled,
    bool? deviceOverridesEnabled,
    bool clearQuietHours = false,
  }) {
    return NotificationPreferencesSnapshot(
      requestAlertsEnabled: requestAlertsEnabled ?? this.requestAlertsEnabled,
      progressAlertsEnabled:
          progressAlertsEnabled ?? this.progressAlertsEnabled,
      completionAlertsEnabled:
          completionAlertsEnabled ?? this.completionAlertsEnabled,
      quietHoursStart:
          clearQuietHours ? null : (quietHoursStart ?? this.quietHoursStart),
      quietHoursEnd:
          clearQuietHours ? null : (quietHoursEnd ?? this.quietHoursEnd),
      friendOverridesEnabled:
          friendOverridesEnabled ?? this.friendOverridesEnabled,
      deviceOverridesEnabled:
          deviceOverridesEnabled ?? this.deviceOverridesEnabled,
    );
  }
}

class NotificationPreferencesStore {
  NotificationPreferencesStore({GetStorage? storage})
      : _storage = storage ?? GetStorage();

  final GetStorage _storage;

  NotificationPreferencesSnapshot read() {
    return NotificationPreferencesSnapshot(
      requestAlertsEnabled:
          _storage.read<bool>(_notificationRequestAlertsKey) ?? true,
      progressAlertsEnabled:
          _storage.read<bool>(_notificationProgressAlertsKey) ?? true,
      completionAlertsEnabled:
          _storage.read<bool>(_notificationCompletionAlertsKey) ?? true,
      quietHoursStart: _storage.read<String>(_notificationQuietStartKey),
      quietHoursEnd: _storage.read<String>(_notificationQuietEndKey),
      friendOverridesEnabled:
          _storage.read<bool>(_notificationFriendOverridesKey) ?? false,
      deviceOverridesEnabled:
          _storage.read<bool>(_notificationDeviceOverridesKey) ?? false,
    );
  }

  Future<void> write(NotificationPreferencesSnapshot snapshot) async {
    await _storage.write(
      _notificationRequestAlertsKey,
      snapshot.requestAlertsEnabled,
    );
    await _storage.write(
      _notificationProgressAlertsKey,
      snapshot.progressAlertsEnabled,
    );
    await _storage.write(
      _notificationCompletionAlertsKey,
      snapshot.completionAlertsEnabled,
    );
    await _storage.write(_notificationQuietStartKey, snapshot.quietHoursStart);
    await _storage.write(_notificationQuietEndKey, snapshot.quietHoursEnd);
    await _storage.write(
      _notificationFriendOverridesKey,
      snapshot.friendOverridesEnabled,
    );
    await _storage.write(
      _notificationDeviceOverridesKey,
      snapshot.deviceOverridesEnabled,
    );
  }
}

NotificationPreferencesSnapshot _readNotificationPreferencesSafely({
  GetStorage? storage,
}) {
  try {
    return NotificationPreferencesStore(storage: storage).read();
  } catch (_) {
    return const NotificationPreferencesSnapshot(
      requestAlertsEnabled: true,
      progressAlertsEnabled: true,
      completionAlertsEnabled: true,
      quietHoursStart: null,
      quietHoursEnd: null,
      friendOverridesEnabled: false,
      deviceOverridesEnabled: false,
    );
  }
}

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
}

bool _shouldDisplayNotificationPayload(
  NotificationPayload? payload,
  NotificationPreferencesSnapshot preferences,
) {
  if (_isWithinQuietHours(preferences)) {
    return false;
  }
  if (payload is TransferRequestNotificationPayload) {
    return preferences.requestAlertsEnabled;
  }
  if (payload is TransferActivityNotificationPayload) {
    return payload.isComplete
        ? preferences.completionAlertsEnabled
        : preferences.progressAlertsEnabled;
  }
  return true;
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
    return minutesNow >= startMinutes && minutesNow <= endMinutes;
  }
  return minutesNow >= startMinutes || minutesNow <= endMinutes;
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
