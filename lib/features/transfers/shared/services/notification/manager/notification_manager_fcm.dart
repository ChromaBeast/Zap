part of '../notification_manager.dart';

extension NotificationManagerFCM on NotificationManager {
  /// Initializes Firebase Cloud Messaging for mobile platforms
  Future<void> _initializeFirebaseMessaging() async {
    if (!CapabilityDetector.hasFirebaseMessagingSupport()) {
      AppResources.log('NotificationManager: FCM not supported on this platform');
      return;
    }

    try {
      // Listen to foreground messages
      FirebaseMessaging.onMessage.listen((RemoteMessage message) {
        AppResources.log('NotificationManager: Foreground message received');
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
        AppResources.log('NotificationManager: App opened from notification');
        final payload = NotificationPayload.tryParse(message.data);
        if (payload != null) {
          _handleMessageData(payload);
        }
      });

      // Handle initial message (app was terminated)
      final initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        AppResources.log('NotificationManager: Handling initial message');
        final payload = NotificationPayload.tryParse(initialMessage.data);
        if (payload != null) {
          _handleMessageData(payload);
        }
      }

      // Listen to token refresh
      _fcm.onTokenRefresh.listen((newToken) {
        AppResources.log('NotificationManager: FCM token refreshed');
        _onTokenRefresh(newToken);
      });

      // Get initial token
      final token = await getToken();
      if (token != null) {
        _onTokenRefresh(token);
      }

      AppResources.log('NotificationManager: FCM initialized');
    } catch (e) {
      AppResources.log('NotificationManager: FCM initialization error: $e');
      rethrow;
    }
  }

  /// Handles FCM token refresh
  void _onTokenRefresh(String token) {
    if (_cachedToken == token) {
      AppResources.log('NotificationManager: Token unchanged, skipping sync');
      return;
    }

    _cachedToken = token;
    AppResources.log('NotificationManager: Token updated');
  }

  /// Gets the current FCM token
  ///
  /// Returns null on platforms that don't support FCM
  Future<String?> getToken() async {
    if (!CapabilityDetector.hasFirebaseMessagingSupport()) {
      AppResources.log('NotificationManager: FCM not supported, no token available');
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
      AppResources.log('NotificationManager: Error getting FCM token: $e');
      return null;
    }
  }

  /// Clears the cached FCM token
  Future<void> clearToken() async {
    _cachedToken = null;
    AppResources.log('NotificationManager: Token cleared');
  }
}
