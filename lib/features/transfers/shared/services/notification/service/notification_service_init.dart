part of '../notification_service.dart';

extension NotificationServiceInit on NotificationService {
  Future<NotificationService> init() async {
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      Get.log('Configuring local_notifier for Desktop');
      try {
        await localNotifier.setup(
          appName: 'Zap',
          shortcutPolicy: ShortcutPolicy.requireCreate,
        );
      } catch (e) {
        Get.log('Error setting up local_notifier: $e');
      }
    }

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('ic_zap_notification');

      final initializationSettingsIOS = DarwinInitializationSettings(
        notificationCategories: <DarwinNotificationCategory>[
          DarwinNotificationCategory(
            NotificationService.transferRequestCategoryId,
            actions: <DarwinNotificationAction>[
              DarwinNotificationAction.plain(
                NotificationService.acceptTransferActionId,
                'Accept',
                options: <DarwinNotificationActionOption>{
                  DarwinNotificationActionOption.foreground,
                },
              ),
              DarwinNotificationAction.plain(
                NotificationService.declineTransferActionId,
                'Decline',
                options: <DarwinNotificationActionOption>{
                  DarwinNotificationActionOption.foreground,
                  DarwinNotificationActionOption.destructive,
                },
              ),
            ],
          ),
        ],
      );

      final initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (details) async {
          await _handleNotificationResponse(details);
        },
        onDidReceiveBackgroundNotificationResponse:
            _notificationBackgroundTapHandler,
      );

      final launchDetails =
          await _localNotifications.getNotificationAppLaunchDetails();
      final launchedFromLocalNotification =
          launchDetails?.didNotificationLaunchApp ?? false;
      final launchResponse = launchDetails?.notificationResponse;
      if (launchedFromLocalNotification && launchResponse != null) {
        await _handleNotificationResponse(launchResponse);
      }
    }

    // Listen to foreground messages and token refresh after initialization.
    if (kIsWeb ||
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        Get.log('Got a message whilst in the foreground!');
        Get.log('Message data: ${message.data}');

        if (!kIsWeb && message.notification != null) {
          // On mobile, FCM foreground messages don't show heads-up by default
          _showLocalNotification(message);
        }

        final payload = NotificationPayload.tryParse(message.data);
        if (payload != null) {
          _handleMessageData(payload);
        }
      });

      // 4. Background Handler
      try {
        FirebaseMessaging.onBackgroundMessage(
            _firebaseMessagingBackgroundHandler);
      } catch (e) {
        Get.log(
            'Background message handler not supported on this platform: $e');
      }

      // 5. Handle App Opened from Notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        Get.log('App opened from notification!');
        final payload = NotificationPayload.tryParse(message.data);
        if (payload != null) {
          _handleMessageData(payload, restoreContext: true);
        }
      });

      // 6. Handle Initial Message (if app was terminated)
      try {
        final initialMessage = await _fcm.getInitialMessage();
        if (initialMessage != null) {
          final payload = NotificationPayload.tryParse(initialMessage.data);
          if (payload != null) {
            _handleMessageData(
              payload,
              coldStart: true,
              restoreContext: true,
            );
          }
        }
      } catch (e) {
        Get.log('getInitialMessage error: $e');
      }

      _fcm.onTokenRefresh.listen((newToken) {
        Get.log('FCM: Token refreshed');
        _syncTokenToDatabase(newToken);
      });

      final currentToken = await getToken();
      if (currentToken != null) {
        _syncTokenToDatabase(currentToken);
      }
    } else {
      Get.log('Skipping FCM listeners on Desktop (Windows/Linux)');
    }

    return this;
  }
}
