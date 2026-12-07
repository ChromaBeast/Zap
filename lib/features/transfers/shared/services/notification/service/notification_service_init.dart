part of '../notification_service.dart';

extension NotificationServiceInit on NotificationService {
  Future<NotificationService> init() async {
    if (_isInitialized || kIsWeb) return this;

    final initializing = _initializing;
    if (initializing != null) {
      return initializing;
    }

    final initFuture = _initOnce();
    _initializing = initFuture;

    try {
      return await initFuture;
    } finally {
      _initializing = null;
    }
  }

  Future<NotificationService> _initOnce() async {
    // Cancel any subscriptions from a previous (failed) init attempt so that
    // re-initialisation is idempotent and doesn't double-subscribe.
    _cancelMessageSubscriptions();

    await _setUpDesktopNotifier();
    await _setUpLocalNotifications();
    await _listenToFirebaseMessages();

    _isInitialized = true;
    return this;
  }

  Future<void> _setUpDesktopNotifier() async {
    if (!_skipPlatformInitializationForTesting &&
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      Zap.log('Configuring local_notifier for Desktop');
      try {
        await localNotifier.setup(
          appName: 'Zap',
          shortcutPolicy: ShortcutPolicy.requireCreate,
        );
      } catch (e) {
        Zap.log('Error setting up local_notifier: $e');
      }
    }
  }

  Future<void> _setUpLocalNotifications() async {
    if (!_skipPlatformInitializationForTesting &&
        !kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('ic_zap_notification');

      final initializationSettingsIOS = _buildDarwinInitializationSettings();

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

      await registerZapNotificationChannels(_localNotifications);
      await _sweepStaleNotifications();

      final launchDetails =
          await _localNotifications.getNotificationAppLaunchDetails();
      final launchedFromLocalNotification =
          launchDetails?.didNotificationLaunchApp ?? false;
      final launchResponse = launchDetails?.notificationResponse;
      if (launchedFromLocalNotification && launchResponse != null) {
        await _handleNotificationResponse(launchResponse);
      }
    }
  }

  /// Foreground messages, opened-app taps, the cold-start message and token
  /// refreshes. Mobile and web only.
  Future<void> _listenToFirebaseMessages() async {
    // Listen to foreground messages and token refresh after initialization.
    if (kIsWeb ||
        (defaultTargetPlatform == TargetPlatform.android ||
            defaultTargetPlatform == TargetPlatform.iOS)) {
      _foregroundMessageSubscription =
          _foregroundMessages.listen((RemoteMessage message) {
        Zap.log('Got a message whilst in the foreground!');
        Zap.log('Message data: ${message.data}');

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
      if (!NotificationService._backgroundHandlerRegistered) {
        try {
          _backgroundMessageRegistrar(_firebaseMessagingBackgroundHandler);
          NotificationService._backgroundHandlerRegistered = true;
        } catch (e) {
          Zap.log(
              'Background message handler not supported on this platform: $e');
        }
      }

      // 5. Handle App Opened from Notification
      _openedAppMessageSubscription =
          _openedAppMessages.listen((RemoteMessage message) {
        Zap.log('App opened from notification!');
        final payload = NotificationPayload.tryParse(message.data);
        if (payload != null) {
          _handleMessageData(payload, restoreContext: true);
        }
      });

      // 6. Handle Initial Message (if app was terminated)
      await _handleInitialMessage();

      _tokenRefreshSubscription = _tokenRefreshes.listen((newToken) {
        Zap.log('FCM: Token refreshed');
        _syncToken(newToken);
      });

      final currentToken = await (_tokenProvider?.call() ?? getToken());
      if (currentToken != null) {
        _syncToken(currentToken);
      }
    } else {
      Zap.log('Skipping FCM listeners on Desktop');
    }
  }

  Future<void> _handleInitialMessage() async {
    try {
      final initialMessageProvider = _initialMessageProvider;
      RemoteMessage? initialMessage;
      if (initialMessageProvider != null) {
        initialMessage = await initialMessageProvider();
      } else {
        final fcm = _fcm;
        if (fcm != null) {
          initialMessage = await fcm.getInitialMessage();
        }
      }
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
      Zap.log('getInitialMessage error: $e');
    }
  }
}

extension NotificationServicePermissions on NotificationService {
  Future<NotificationPermissionState> ensureNotificationPermission({
    bool prompt = true,
  }) async {
    final permissions = Zap.find<PermissionService>();
    final currentState = await permissions.getNotificationPermissionState();
    if (currentState == NotificationPermissionState.notRequired ||
        currentState == NotificationPermissionState.granted) {
      return currentState;
    }
    if (!prompt) {
      return currentState;
    }

    final granted = await permissions.requestNotificationPermission();
    if (granted) {
      return NotificationPermissionState.granted;
    }
    return permissions.getNotificationPermissionState();
  }
}
