import 'dart:async';
import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Handle background message
  Get.log('Handling a background message: ${message.messageId}');
}

class NotificationService extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static NotificationService get to => Get.find<NotificationService>();

  Future<NotificationService> init() async {
    // 1. Request Permission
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

    if (!kIsWeb) {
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

    // 3. Listen to Foreground Messages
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
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // 5. Handle App Opened from Notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      Get.log('App opened from notification!');
      _handleMessageData(message.data);
    });

    // 6. Handle Initial Message (if app was terminated)
    RemoteMessage? initialMessage = await _fcm.getInitialMessage();
    if (initialMessage != null) {
      _handleMessageData(initialMessage.data);
    }

    return this;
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

  void _handleMessageData(Map<String, dynamic> data) {
    if (data['type'] == 'transfer_request') {
      final senderId = data['senderId'];
      final filename = data['filename'];

      Get.log('Social Nudge received for $filename from $senderId');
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
    return await _fcm.getToken();
  }
}
