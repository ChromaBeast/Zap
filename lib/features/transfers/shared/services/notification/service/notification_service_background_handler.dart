part of '../notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kIsWeb) return;

  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await connectFirebaseEmulators();

  final localNotifications = FlutterLocalNotificationsPlugin();
  const initializationSettings = InitializationSettings(
    android: AndroidInitializationSettings('ic_zap_notification'),
    iOS: DarwinInitializationSettings(),
  );
  await localNotifications.initialize(settings: initializationSettings);
  await _loadNotificationLanguage();
  await registerZapNotificationChannels(localNotifications);

  final payload = NotificationPayload.tryParse(message.data);
  if (payload is TransferRequestNotificationPayload) {
    await _awaitRestoredSession();
  }
  if (_isForAnotherAccount(payload)) return;
  final preferences = _readNotificationPreferencesSafely();
  if (!_shouldDisplayNotificationPayload(payload, preferences)) {
    return;
  }
  final isTransferRequest = payload is TransferRequestNotificationPayload;
  final resolvedNotification = _resolveNotificationPresentation(
    message: message,
    payload: payload,
  );

  final androidDetails = isTransferRequest
      ? await _buildTransferRequestAndroidDetails(includeActions: true)
      : await _buildDefaultAndroidMessageDetails();

  final platformDetails = NotificationDetails(
    android: androidDetails,
    iOS: isTransferRequest
        ? const DarwinNotificationDetails(
            categoryIdentifier: NotificationService.transferRequestCategoryId,
            threadIdentifier: _darwinRequestsThread,
          )
        : null,
  );

  // Derive the notification ID using the same key format used by the foreground
  // service (_transferRequestKey / _notificationIdForKey) so that
  // _cancelNotificationKey in the foreground can dismiss this notification.
  final String notificationKey;
  if (payload is TransferRequestNotificationPayload &&
      payload.requestId != null &&
      payload.requestId!.trim().isNotEmpty) {
    notificationKey = 'transfer_request:${payload.requestId!.trim()}';
  } else if (payload is TransferRequestNotificationPayload) {
    final senderId = (payload.senderId ?? 'unknown').trim().toLowerCase();
    final fileName = payload.filename.trim().toLowerCase();
    notificationKey = 'transfer_request:$senderId:$fileName';
  } else {
    notificationKey =
        'fcm:${message.messageId ?? DateTime.now().millisecondsSinceEpoch}';
  }
  final notificationId = _deterministicNotificationId(notificationKey);

  await localNotifications.show(
    id: notificationId,
    title: resolvedNotification.title,
    body: resolvedNotification.body,
    notificationDetails: platformDetails,
    payload: jsonEncode(message.data),
  );
}

@pragma('vm:entry-point')
Future<void> _notificationBackgroundTapHandler(
  NotificationResponse details,
) async {
  if (kIsWeb) return;
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await connectFirebaseEmulators();
  await _handleNotificationBackgroundAction(details);
}
