part of '../notification_service.dart';

extension NotificationServiceInit on NotificationService {
  Future<NotificationService> init() async {
    // 1. Request Permission (Skip on Windows/Linux as FCM/Permission handler might not support or be needed the same way)
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      Get.log('Configuring local_notifier for Desktop');
      try {
        await localNotifier.setup(
          appName: 'UniShare',
          shortcutPolicy: ShortcutPolicy.requireCreate,
        );
      } catch (e) {
        Get.log('Error setting up local_notifier: $e');
      }
    } else {
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        Get.log('User granted permission');
      } else {
        Get.log('User declined or has not accepted permission');
      }
    }

    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      // 2. Local Notifications Setup (Mobile only)
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('ic_unishare_notification');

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

    // 3. Listen to Foreground Messages (Skip on Desktop if plugin throws)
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
          _handleMessageData(payload);
        }
      });

      // 6. Handle Initial Message (if app was terminated)
      try {
        RemoteMessage? initialMessage = await _fcm.getInitialMessage();
        if (initialMessage != null) {
          final payload = NotificationPayload.tryParse(initialMessage.data);
          if (payload != null) {
            _handleMessageData(payload, coldStart: true);
          }
        }
      } catch (e) {
        Get.log('getInitialMessage error: $e');
      }

      // 7. Listen to Token Refresh
      _fcm.onTokenRefresh.listen((newToken) {
        Get.log('FCM: Token refreshed');
        _syncTokenToDatabase(newToken);
      });

      // 8. Initial Token Sync (only if changed)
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
