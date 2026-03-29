import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:get/get.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/shared/utils/capability_detector.dart';
import 'package:unishare_app/shared/utils/platform_detector.dart';
import 'package:unishare_app/features/transfers/shared/services/notification/notification_payload.dart';

part 'manager/notification_manager_fcm.dart';
part 'manager/notification_manager_display.dart';

/// Background message handler for Firebase Cloud Messaging
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  Get.log('Handling a background message: ${message.messageId}');
}

/// NotificationManager handles local notifications, Firebase Cloud Messaging,
/// and provides platform-appropriate notification behavior.
class NotificationManager extends GetxService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Cached token to prevent redundant database writes
  String? _cachedToken;

  /// Callback for handling notification data
  void Function(NotificationPayload)? _onMessageDataReceived;

  /// Returns true if system notifications are supported on this platform
  bool get isSupported => CapabilityDetector.hasNotificationSupport();

  static NotificationManager get to => Get.find<NotificationManager>();

  /// Initializes the notification system with platform-appropriate configuration
  Future<NotificationManager> initialize({
    void Function(NotificationPayload)? onMessageDataReceived,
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
          AndroidInitializationSettings('ic_unishare_notification');

      const DarwinInitializationSettings initializationSettingsIOS =
          DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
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
              final payload = NotificationPayload.tryParse(details.payload!);
              if (payload != null) {
                _handleMessageData(payload);
              }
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

  /// Handles notification data and invokes the callback if set
  void _handleMessageData(NotificationPayload payload) {
    try {
      Get.log(
          'NotificationManager: Handling message payload: ${payload.toJson()}');
      _onMessageDataReceived?.call(payload);
    } catch (e) {
      Get.log('NotificationManager: Error handling message data: $e');
    }
  }

  /// Cleanup method to be called on logout or service disposal
  void cleanup() {
    _cachedToken = null;
    _onMessageDataReceived = null;
    Get.log('NotificationManager: Cleaned up');
  }
}
