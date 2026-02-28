import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart' show EdgeInsets;
import 'package:get/get.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:unishare_app/core/utils/capability_detector.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';

/// Background message handler for Firebase Cloud Messaging
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Get.log('Handling a background message: ${message.messageId}');
}

/// NotificationManager handles local notifications, Firebase Cloud Messaging,
/// and provides platform-appropriate notification behavior.
///
/// Platform Support:
/// - Android/iOS: Full local notifications and FCM support
/// - Windows: In-app status updates as fallback (no system notifications)
///
/// Requirements: 6.1, 6.2, 6.3
class NotificationManager extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Cached token to prevent redundant database writes
  String? _cachedToken;

  /// Callback for handling notification data
  Function(Map<String, dynamic>)? _onMessageDataReceived;

  /// Returns true if system notifications are supported on this platform
  bool get isSupported => CapabilityDetector.hasNotificationSupport();

  static NotificationManager get to => Get.find<NotificationManager>();

  /// Initializes the notification system with platform-appropriate configuration
  ///
  /// - On Android/iOS: Initializes local notifications and FCM
  /// - On Windows: Skips notification initialization (uses in-app fallback)
  ///
  /// Throws: Exception if initialization fails on supported platforms
  Future<NotificationManager> initialize({
    Function(Map<String, dynamic>)? onMessageDataReceived,
  }) async {
    _onMessageDataReceived = onMessageDataReceived;

    try {
      if (!isSupported) {
        Get.log(
            'NotificationManager: Platform does not support notifications, using in-app fallback');
        return this;
      }

      await _initializeLocalNotifications();
      await _initializeFirebaseMessaging();

      Get.log('NotificationManager: Initialized successfully');
    } catch (e, stackTrace) {
      Get.log('NotificationManager: Initialization error: $e');
      Get.log('Stack trace: $stackTrace');
      // Don't rethrow - gracefully degrade to in-app notifications
    }

    return this;
  }

  /// Initializes local notifications for Android and iOS
  Future<void> _initializeLocalNotifications() async {
    if (!isSupported) return;

    try {
      if (PlatformDetector.isDesktop) {
        await localNotifier.setup(
          appName: 'UniShare',
          shortcutPolicy: ShortcutPolicy.requireCreate,
        );
        Get.log('NotificationManager: Desktop local_notifier initialized');
        return;
      }

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          if (details.payload != null) {
            try {
              final data = jsonDecode(details.payload!);
              _handleMessageData(data);
            } catch (e) {
              Get.log('Error parsing notification payload: $e');
            }
          }
        },
      );

      Get.log('NotificationManager: Local notifications initialized');
    } catch (e) {
      Get.log(
          'NotificationManager: Local notification initialization error: $e');
      rethrow;
    }
  }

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
        _handleMessageData(message.data);
      });

      // Set up background message handler
      FirebaseMessaging.onBackgroundMessage(
          _firebaseMessagingBackgroundHandler);

      // Handle app opened from notification
      FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
        Get.log('NotificationManager: App opened from notification');
        _handleMessageData(message.data);
      });

      // Handle initial message (app was terminated)
      RemoteMessage? initialMessage = await _fcm.getInitialMessage();
      if (initialMessage != null) {
        Get.log('NotificationManager: Handling initial message');
        _handleMessageData(initialMessage.data);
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

  /// Shows a local notification with the given title, body, and optional payload
  ///
  /// On platforms without notification support, falls back to in-app status
  Future<void> showNotification({
    required String title,
    required String body,
    String? payload,
  }) async {
    if (!isSupported) {
      // Fallback to in-app status for unsupported platforms
      await showInAppStatus(message: '$title: $body');
      return;
    }

    try {
      if (PlatformDetector.isDesktop) {
        LocalNotification notification = LocalNotification(
          title: title,
          body: body,
        );
        notification.onClick = () {
          if (payload != null) {
            try {
              final data = jsonDecode(payload);
              _handleMessageData(data);
            } catch (e) {
              Get.log('Error parsing desktop notification payload: $e');
            }
          }
        };
        await notification.show();
        Get.log('NotificationManager: Desktop Notification shown - $title');
        return;
      }

      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'unishare_default',
        'UniShare Notifications',
        channelDescription: 'General notifications for UniShare',
        importance: Importance.high,
        priority: Priority.high,
        showWhen: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: platformDetails,
        payload: payload,
      );

      Get.log('NotificationManager: Notification shown - $title');
    } catch (e) {
      Get.log('NotificationManager: Error showing notification: $e');
      // Fallback to in-app status on error
      await showInAppStatus(message: '$title: $body');
    }
  }

  /// Shows an in-app status message as a fallback for platforms without notification support
  ///
  /// This is used on Windows and other desktop platforms where system notifications
  /// are not available or when notification display fails
  Future<void> showInAppStatus({required String message}) async {
    Get.snackbar(
      'Notification',
      message,
      snackPosition: SnackPosition.TOP,
      duration: const Duration(seconds: 4),
      backgroundColor: Get.theme.primaryColor.withValues(alpha: 0.9),
      colorText: Get.theme.colorScheme.onPrimary,
      margin: const EdgeInsets.all(8),
    );

    Get.log('NotificationManager: In-app status shown - $message');
  }

  /// Shows a local notification from a Firebase Cloud Messaging message
  Future<void> _showLocalNotification(RemoteMessage message) async {
    if (!isSupported) return;

    try {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'unishare_fcm',
        'UniShare Messages',
        channelDescription: 'Push notifications from UniShare',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
      );

      const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
        presentAlert: true,
        presentBadge: true,
        presentSound: true,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
        iOS: iosDetails,
      );

      await _localNotifications.show(
        id: message.hashCode,
        title: message.notification?.title ?? 'UniShare',
        body: message.notification?.body ?? '',
        notificationDetails: platformDetails,
        payload: jsonEncode(message.data),
      );
    } catch (e) {
      Get.log('NotificationManager: Error showing FCM notification: $e');
    }
  }

  /// Handles notification data and invokes the callback if set
  void _handleMessageData(Map<String, dynamic> data) {
    try {
      Get.log('NotificationManager: Handling message data: $data');
      _onMessageDataReceived?.call(data);
    } catch (e) {
      Get.log('NotificationManager: Error handling message data: $e');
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

  /// Cleanup method to be called on logout or service disposal
  void cleanup() {
    _cachedToken = null;
    _onMessageDataReceived = null;
    Get.log('NotificationManager: Cleaned up');
  }
}
