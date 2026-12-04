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

  /// A plain copy for the user's data export.
  Map<String, dynamic> toJson() => {
        'requestAlertsEnabled': requestAlertsEnabled,
        'progressAlertsEnabled': progressAlertsEnabled,
        'completionAlertsEnabled': completionAlertsEnabled,
        'quietHoursStart': quietHoursStart,
        'quietHoursEnd': quietHoursEnd,
        'friendOverridesEnabled': friendOverridesEnabled,
        'deviceOverridesEnabled': deviceOverridesEnabled,
        'friendOverrides': {
          for (final entry in friendOverrides.entries)
            entry.key: entry.value.toJson(),
        },
        'deviceOverrides': {
          for (final entry in deviceOverrides.entries)
            entry.key: entry.value.toJson(),
        },
      };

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
