part of '../notification_service.dart';

const Duration _transferRequestUiSuppressionWindow = Duration(seconds: 10);
const Duration _transferIconAnimationInterval = Duration(milliseconds: 1500);
const Duration _transferRequestResolveRetryDelay = Duration(milliseconds: 300);
const int _transferRequestResolveRetryAttempts = 8;

int _deterministicNotificationId(String key) {
  var hash = 0x811c9dc5;
  for (var i = 0; i < key.length; i++) {
    hash ^= key.codeUnitAt(i);
    hash = (hash * 0x01000193) & 0xffffffff;
  }
  return hash & 0x7fffffff;
}

int _notificationIdForKey(NotificationService service, String key) {
  return service._notificationIdsByKey.putIfAbsent(
    key,
    () => _deterministicNotificationId(key),
  );
}

String _normalizeNotificationSegment(String value) {
  return value.trim().toLowerCase();
}

String _transferRequestKey(TransferRequestNotificationPayload payload) {
  if (payload.requestId != null && payload.requestId!.trim().isNotEmpty) {
    return 'transfer_request:${payload.requestId!.trim()}';
  }
  final senderId = _normalizeNotificationSegment(payload.senderId ?? 'unknown');
  final fileName = _normalizeNotificationSegment(payload.filename);
  return 'transfer_request:$senderId:$fileName';
}

Iterable<String> _transferRequestSuppressionKeys(
  TransferRequestNotificationPayload payload,
) sync* {
  final requestId = payload.requestId?.trim();
  if (requestId != null && requestId.isNotEmpty) {
    yield requestId;
  }
  yield _transferRequestKey(payload);
}

void _suppressTransferRequestUiFor(
  NotificationService service,
  TransferRequestNotificationPayload payload,
) {
  final now = DateTime.now();
  for (final key in _transferRequestSuppressionKeys(payload)) {
    service._suppressedTransferRequestUi[key] = now;
  }
}

bool _isTransferRequestUiSuppressed(
  NotificationService service,
  TransferRequestNotificationPayload payload,
) {
  for (final key in _transferRequestSuppressionKeys(payload)) {
    final suppressedAt = service._suppressedTransferRequestUi[key];
    if (suppressedAt == null) {
      continue;
    }
    final stillSuppressed = DateTime.now().difference(suppressedAt) <=
        _transferRequestUiSuppressionWindow;
    if (stillSuppressed) {
      return true;
    }
    service._suppressedTransferRequestUi.remove(key);
  }
  return false;
}

String _transferNotificationKey(String transferId) {
  return 'transfer:$transferId';
}

Future<void> _cancelNotificationKey(
  NotificationService service,
  String key,
) async {
  service._notificationIdsByKey.remove(key);
  service._pendingTransferRequestKeys.remove(key);
  final id = _deterministicNotificationId(key);
  if (!kIsWeb) await service._localNotifications.cancel(id: id);
  if (!kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS)) {
    final desktop = service._desktopNotificationsById.remove(key);
    if (desktop != null) {
      try {
        await desktop.close();
        desktop.destroy();
      } catch (_) {}
    }
  }
}

Future<void> _cancelPendingRequestNotificationsForFile(
  NotificationService service,
  String fileName,
) async {
  final normalizedFileName = _normalizeNotificationSegment(fileName);
  final keysToCancel = service._pendingTransferRequestKeys
      .where((key) => key.endsWith(':$normalizedFileName'))
      .toList();

  for (final key in keysToCancel) {
    await _cancelNotificationKey(service, key);
  }
}

bool _isMainShellActive() {
  return isMainShellVisible();
}

String _progressBody(String body, double progress) {
  final percent = (progress * 100).clamp(0, 100).round();
  return '$body ($percent%)';
}

extension NotificationServiceDisplay on NotificationService {
  Future<void> dismissTransferRequestNotification(String requestId) async {
    final normalized = requestId.trim();
    if (normalized.isEmpty) return;
    // _cancelNotificationKey uses the full key hash — the same hash used when
    // the notification was posted — so no additional cancel call is needed.
    await _cancelNotificationKey(this, 'transfer_request:$normalized');
    _suppressedTransferRequestUi.remove(normalized);
    _recentTransferRequestPayloads.remove('transfer_request:$normalized');
  }

  void _showLocalNotification(RemoteMessage message) async {
    if (kIsWeb) return;

    final payload = NotificationPayload.tryParse(message.data);
    final preferences = notificationPreferences;
    if (!_shouldDisplayNotificationPayload(payload, preferences)) {
      return;
    }
    final presentation = _resolveNotificationPresentation(
      message: message,
      payload: payload,
    );
    final notificationKey = payload is TransferRequestNotificationPayload
        ? _transferRequestKey(payload)
        : payload is TransferActivityNotificationPayload &&
                payload.transferId.trim().isNotEmpty
            ? _transferNotificationKey(payload.transferId)
            : 'fcm:${message.messageId ?? message.hashCode}';
    final notificationId = _notificationIdForKey(this, notificationKey);
    if (payload is TransferRequestNotificationPayload) {
      _pendingTransferRequestKeys.add(notificationKey);
      FeedbackSounds.instance.play(SoundEvent.transferRequest);
    }

    final androidDetails = payload is TransferRequestNotificationPayload
        ? await _buildTransferRequestAndroidDetails(
            includeActions: true,
            playSound: false,
          )
        : await _buildDefaultAndroidMessageDetails();
    final platformDetails = NotificationDetails(
      android: androidDetails,
      iOS: payload is TransferRequestNotificationPayload
          ? const DarwinNotificationDetails(
              categoryIdentifier: NotificationService.transferRequestCategoryId,
            )
          : null,
    );

    try {
      await _localNotifications.show(
        id: notificationId,
        title: presentation.title,
        body: presentation.body,
        notificationDetails: platformDetails,
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      Zap.log('Failed to show notification: $e');
      try {
        await _localNotifications.show(
          id: notificationId,
          title: presentation.title,
          body: presentation.body,
          notificationDetails: NotificationDetails(
            android: await _buildDefaultAndroidMessageDetails(),
          ),
          payload: jsonEncode(message.data),
        );
      } catch (_) {}
    }
  }
}
