part of '../notification_manager.dart';

extension NotificationManagerFCM on NotificationManager {
  /// Initializes Firebase Cloud Messaging for mobile platforms
  Future<void> _initializeFirebaseMessaging() async {
    if (!CapabilityDetector.hasFirebaseMessagingSupport()) {
      Get.log('NotificationManager: FCM not supported on this platform');
      return;
    }

    try {
      // Request notification permissions
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
        provisional: false,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized) {
        Get.log('NotificationManager: User granted notification permission');
      } else if (settings.authorizationStatus ==
          AuthorizationStatus.provisional) {
        Get.log('NotificationManager: User granted provisional permission');
      } else {
        Get.log('NotificationManager: User declined notification permission');
      }

      // Listen to foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        Get.log('NotificationManager: Foreground message received');
        _showLocalNotification(message);
        final payload = NotificationPayload.tryParse(message.data);
        if (payload != null) {
          _handleMessageData(payload);
        }
      });

      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // Handle app opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        Get.log('NotificationManager: App opened from notification');
        final payload = NotificationPayload.tryParse(message.data);
        if (payload != null) {
          _handleMessageData(payload);
        }
      });

      // Handle initial message (app was terminated)
      RemoteMessage? initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        Get.log('NotificationManager: Handling initial message');
        final payload = NotificationPayload.tryParse(initialMessage.data);
        if (payload != null) {
          _handleMessageData(payload);
        }
      }

      // Listen to token refresh
      _fcm.onTokenRefresh.listen((newToken) {
        Get.log('NotificationManager: FCM token refreshed');
        _onTokenRefresh(newToken);
      });

      // Get initial token
      final token = await getToken();
      if (token != null) {
        _onTokenRefresh(token);
      }

      Get.log('NotificationManager: FCM initialized');
    } catch (e) {
      Get.log('NotificationManager: FCM initialization error: $e');
      rethrow;
    }
  }

  /// Handles FCM token refresh
  void _onTokenRefresh(String token) {
    if (_cachedToken == token) {
      Get.log('NotificationManager: Token unchanged, skipping sync');
      return;
    }

    _cachedToken = token;
    Get.log('NotificationManager: Token updated');
  }

  /// Gets the current FCM token
  ///
  /// Returns null on platforms that don't support FCM
  Future<String?> getToken() async {
    if (!CapabilityDetector.hasFirebaseMessagingSupport()) {
      Get.log('NotificationManager: FCM not supported, no token available');
      return null;
    }

    try {
      if (kIsWeb) {
        // Web requires VAPID key
        return await _fcm.getToken(
          vapidKey:
              "BPwQP0XC4jtvW-PZtjUk8fMiSU5M1dk-y30ddtgWi0Sg6FQ7J1kN36_HL6oVYugsOS7t2dt1oxo0tJKkbWCRMMY",
        );
      }
      return await _fcm.getToken();
    } catch (e) {
      Get.log('NotificationManager: Error getting FCM token: $e');
      return null;
    }
  }

  /// Clears the cached FCM token
  Future<void> clearToken() async {
    _cachedToken = null;
    Get.log('NotificationManager: Token cleared');
  }
}
