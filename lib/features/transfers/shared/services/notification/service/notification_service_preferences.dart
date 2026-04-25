part of '../notification_service.dart';

const _notificationRequestAlertsKey = 'notification.requestAlertsEnabled';
const _notificationProgressAlertsKey = 'notification.progressAlertsEnabled';
const _notificationCompletionAlertsKey = 'notification.completionAlertsEnabled';
const _notificationQuietStartKey = 'notification.quietHoursStart';
const _notificationQuietEndKey = 'notification.quietHoursEnd';
const _notificationFriendOverridesKey = 'notification.friendOverridesEnabled';
const _notificationDeviceOverridesKey = 'notification.deviceOverridesEnabled';
const _notificationFriendRulesKey = 'notification.friendRulesV2';
const _notificationDeviceRulesKey = 'notification.deviceRulesV2';

class NotificationPreferenceOverride {
  const NotificationPreferenceOverride({
    this.requestAlertsEnabled,
    this.progressAlertsEnabled,
    this.completionAlertsEnabled,
  });

  final bool? requestAlertsEnabled;
  final bool? progressAlertsEnabled;
  final bool? completionAlertsEnabled;

  bool get isEmpty =>
      requestAlertsEnabled == null &&
      progressAlertsEnabled == null &&
      completionAlertsEnabled == null;

  NotificationPreferenceOverride copyWith({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
  }) {
    return NotificationPreferenceOverride(
      requestAlertsEnabled: requestAlertsEnabled ?? this.requestAlertsEnabled,
      progressAlertsEnabled:
          progressAlertsEnabled ?? this.progressAlertsEnabled,
      completionAlertsEnabled:
          completionAlertsEnabled ?? this.completionAlertsEnabled,
    );
  }

  factory NotificationPreferenceOverride.fromJson(Map<dynamic, dynamic> json) {
    return NotificationPreferenceOverride(
      requestAlertsEnabled: json['requestAlertsEnabled'] as bool?,
      progressAlertsEnabled: json['progressAlertsEnabled'] as bool?,
      completionAlertsEnabled: json['completionAlertsEnabled'] as bool?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (requestAlertsEnabled != null)
        'requestAlertsEnabled': requestAlertsEnabled,
      if (progressAlertsEnabled != null)
        'progressAlertsEnabled': progressAlertsEnabled,
      if (completionAlertsEnabled != null)
        'completionAlertsEnabled': completionAlertsEnabled,
    };
  }
}

class NotificationPreferencesSnapshot {
  const NotificationPreferencesSnapshot({
    required this.requestAlertsEnabled,
    required this.progressAlertsEnabled,
    required this.completionAlertsEnabled,
    this.quietHoursStart,
    this.quietHoursEnd,
    this.friendOverridesEnabled = false,
    this.deviceOverridesEnabled = false,
    this.friendOverrides = const {},
    this.deviceOverrides = const {},
  });

  final bool requestAlertsEnabled;
  final bool progressAlertsEnabled;
  final bool completionAlertsEnabled;
  final String? quietHoursStart;
  final String? quietHoursEnd;
  final bool friendOverridesEnabled;
  final bool deviceOverridesEnabled;
  final Map<String, NotificationPreferenceOverride> friendOverrides;
  final Map<String, NotificationPreferenceOverride> deviceOverrides;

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
    Map<String, NotificationPreferenceOverride>? friendOverrides,
    Map<String, NotificationPreferenceOverride>? deviceOverrides,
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
      friendOverrides: friendOverrides ?? this.friendOverrides,
      deviceOverrides: deviceOverrides ?? this.deviceOverrides,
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
      friendOverrides: _readOverridesMap(_storage.read<Map<dynamic, dynamic>>(
        _notificationFriendRulesKey,
      )),
      deviceOverrides: _readOverridesMap(_storage.read<Map<dynamic, dynamic>>(
        _notificationDeviceRulesKey,
      )),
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
    await _storage.write(
      _notificationFriendRulesKey,
      _encodeOverridesMap(snapshot.friendOverrides),
    );
    await _storage.write(
      _notificationDeviceRulesKey,
      _encodeOverridesMap(snapshot.deviceOverrides),
    );
  }
}

Map<String, NotificationPreferenceOverride> _readOverridesMap(
  Map<dynamic, dynamic>? raw,
) {
  if (raw == null) return const {};
  final parsed = <String, NotificationPreferenceOverride>{};
  for (final entry in raw.entries) {
    final key = entry.key?.toString().trim();
    if (key == null || key.isEmpty) continue;
    final value = entry.value;
    if (value is Map) {
      final override = NotificationPreferenceOverride.fromJson(value);
      if (!override.isEmpty) {
        parsed[key] = override;
      }
    }
  }
  return parsed;
}

Map<String, dynamic> _encodeOverridesMap(
  Map<String, NotificationPreferenceOverride> source,
) {
  return {
    for (final entry in source.entries)
      if (!entry.value.isEmpty) entry.key: entry.value.toJson(),
  };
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
      friendOverrides: {},
      deviceOverrides: {},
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
