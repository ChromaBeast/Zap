import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:get/get.dart';
import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/services/device_service.dart';
import 'package:local_notifier/local_notifier.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background message
  Get.log('Handling a background message: ${message.messageId}');
}

class NotificationService extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Cached token to prevent redundant database writes
  String? _cachedToken;

  static NotificationService get to => Get.find<NotificationService>();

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
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings();

      const InitializationSettings initializationSettings =
          InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsIOS,
      );

      await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (details) {
          if (details.payload != null) {
            final data = jsonDecode(details.payload!);
            _handleMessageData(data);
          }
        },
      );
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

        _handleMessageData(message.data);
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
        _handleMessageData(message.data);
      });

      // 6. Handle Initial Message (if app was terminated)
      try {
        RemoteMessage? initialMessage = await _fcm.getInitialMessage();
        if (initialMessage != null) {
          _handleMessageData(initialMessage.data);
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

  /// Syncs FCM token to database only if it has changed.
  /// This reduces unnecessary Firebase writes on every app launch.
  void _syncTokenToDatabase(String token) {
    // Skip if token hasn't changed
    if (_cachedToken == token) {
      Get.log('FCM: Token unchanged, skipping sync');
      return;
    }

    _cachedToken = token;

    if (Get.isRegistered<DeviceService>()) {
      Get.find<DeviceService>().updateFcmToken(token);
      Get.log('FCM: Token synced to database');
    }
  }

  void _showLocalNotification(RemoteMessage message) async {
    if (kIsWeb) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
      'unishare_transfers',
      'File Transfers',
      channelDescription: 'Notifications for incoming file transfers',
      importance: Importance.max,
      priority: Priority.high,
      showWhen: true,
    );

    const NotificationDetails platformChannelSpecifics =
        NotificationDetails(android: androidPlatformChannelSpecifics);

    await _localNotifications.show(
      id: message.hashCode,
      title: message.notification?.title,
      body: message.notification?.body,
      notificationDetails: platformChannelSpecifics,
      payload: jsonEncode(message.data),
    );
  }

  Future<void> showTransferNotification({
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    if (kIsWeb) return;

    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        LocalNotification notification = LocalNotification(
          title: title,
          body: body,
        );
        notification.onClick = () {
          if (data != null) {
            _handleMessageData(data);
          }
        };
        await notification.show();
      } catch (e) {
        Get.log('Error showing desktop notification: $e');
      }
    } else {
      const AndroidNotificationDetails androidDetails =
          AndroidNotificationDetails(
        'unishare_transfers_manual',
        'Manual Transfers',
        channelDescription: 'Notifications for manual file transfers',
        importance: Importance.max,
        priority: Priority.high,
        showWhen: true,
      );

      const NotificationDetails platformDetails =
          NotificationDetails(android: androidDetails);

      await _localNotifications.show(
        id: DateTime.now().millisecondsSinceEpoch ~/ 1000,
        title: title,
        body: body,
        notificationDetails: platformDetails,
        payload: data != null ? jsonEncode(data) : null,
      );
    }
  }

  void _handleMessageData(Map<String, dynamic> data) {
    if (data['type'] == 'transfer_request') {
      final senderName = data['senderName'] as String? ?? 'Someone';
      final filename = data['filename'] as String? ?? 'a file';

      Get.log('Social Nudge received for $filename from $senderName');

      // Navigate to home so the RTDB incomingRequests watcher in
      // FriendShareController has a live context to show the dialog.
      final currentRoute = Get.currentRoute;
      if (currentRoute != AppRoutes.home) {
        Get.toNamed(AppRoutes.home);
      }

      // Show a heads-up banner. The actual accept/reject dialog is driven
      // by the RTDB incomingRequests watcher in FriendShareController.
      Get.snackbar(
        '📥 Incoming File',
        '$senderName wants to send you "$filename"',
        snackPosition: SnackPosition.TOP,
        duration: const Duration(seconds: 6),
        backgroundColor: AppTheme.primaryColor.withValues(alpha: 0.12),
        colorText: Get.theme.colorScheme.onSurface,
        onTap: (_) {
          // Tapping the banner re-routes to home in case nav already moved.
          if (Get.currentRoute != AppRoutes.home) {
            Get.toNamed(AppRoutes.home);
          }
        },
      );
    }
  }

  Future<String?> getToken() async {
    if (kIsWeb) {
      // IMPORTANT: Need VAPID key for Web Push
      // Format: _fcm.getToken(vapidKey: "YOUR_VAPID_KEY");
      // Using a placeholder - user should update this in Firebase Console
      try {
        return await _fcm.getToken(
          vapidKey:
              "BPwQP0XC4jtvW-PZtjUk8fMiSU5M1dk-y30ddtgWi0Sg6FQ7J1kN36_HL6oVYugsOS7t2dt1oxo0tJKkbWCRMMY", // Placeholder
        );
      } catch (e) {
        Get.log('Web getToken failed: $e');
        return null;
      }
    }
    if (!kIsWeb &&
        (defaultTargetPlatform == TargetPlatform.windows ||
            defaultTargetPlatform == TargetPlatform.linux ||
            defaultTargetPlatform == TargetPlatform.macOS)) {
      Get.log('Skipping getToken on Desktop');
      return null;
    }
    return await _fcm.getToken();
  }

  /// Clears the FCM token from the device's database entry.
  /// Call this when user logs out to stop receiving notifications.
  Future<void> clearFcmToken() async {
    _cachedToken = null;

    if (Get.isRegistered<DeviceService>()) {
      await Get.find<DeviceService>().clearFcmToken();
      Get.log('FCM: Token cleared from database');
    }
  }

  /// Cleanup method to be called on logout
  void cleanup() {
    _cachedToken = null;
    Get.log('NotificationService: Cleaned up');
  }
}
