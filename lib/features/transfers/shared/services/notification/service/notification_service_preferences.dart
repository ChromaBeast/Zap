part of '../notification_service.dart';

const _notificationRequestAlertsKey = 'notification.requestAlertsEnabled';
const _notificationProgressAlertsKey = 'notification.progressAlertsEnabled';
const _notificationCompletionAlertsKey = 'notification.completionAlertsEnabled';

class NotificationPreferencesSnapshot {
  const NotificationPreferencesSnapshot({
    required this.requestAlertsEnabled,
    required this.progressAlertsEnabled,
    required this.completionAlertsEnabled,
  });

  final bool requestAlertsEnabled;
  final bool progressAlertsEnabled;
  final bool completionAlertsEnabled;

  bool get anyEnabled =>
      requestAlertsEnabled || progressAlertsEnabled || completionAlertsEnabled;

  NotificationPreferencesSnapshot copyWith({
    bool? requestAlertsEnabled,
    bool? progressAlertsEnabled,
    bool? completionAlertsEnabled,
  }) {
    return NotificationPreferencesSnapshot(
      requestAlertsEnabled:
          requestAlertsEnabled ?? this.requestAlertsEnabled,
      progressAlertsEnabled:
          progressAlertsEnabled ?? this.progressAlertsEnabled,
      completionAlertsEnabled:
          completionAlertsEnabled ?? this.completionAlertsEnabled,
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
  }) async {
    final store = NotificationPreferencesStore(storage: _storage);
    final previous = _readNotificationPreferencesSafely(storage: _storage);
    final next = previous.copyWith(
      requestAlertsEnabled: requestAlertsEnabled,
      progressAlertsEnabled: progressAlertsEnabled,
      completionAlertsEnabled: completionAlertsEnabled,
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

  final kind = showCompleteIcon || (progress != null && progress >= 1.0 && !ongoing)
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
