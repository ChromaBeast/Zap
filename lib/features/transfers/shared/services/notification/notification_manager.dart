import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:zap/shared/state/app_runtime.dart';
import 'package:local_notifier/local_notifier.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/utils/capability_detector.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';

part 'manager/notification_manager_fcm.dart';
part 'manager/notification_manager_display.dart';

/// Background message handler for Firebase Cloud Messaging
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  AppResources.log('Handling a background message: ${message.messageId}');
}

/// NotificationManager handles local notifications, Firebase Cloud Messaging,
/// and provides platform-appropriate notification behavior.
class NotificationManager extends AppResource {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  /// Cached token to prevent redundant database writes
  String? _cachedToken;

  /// Callback for handling notification data
  void Function(NotificationPayload)? _onMessageDataReceived;

  /// Returns true if system notifications are supported on this platform
  bool get isSupported => CapabilityDetector.hasNotificationSupport();

  static NotificationManager get to => AppResources.find<NotificationManager>();

  /// Initializes the notification system with platform-appropriate configuration
  Future<NotificationManager> initialize({
    void Function(NotificationPayload)? onMessageDataReceived,
  }) async {
    _onMessageDataReceived = onMessageDataReceived;

    try {
      if (!isSupported) {
        AppResources.log(
            'NotificationManager: Platform does not support notifications, using in-app fallback');
        return this;
      }

      await _initializeLocalNotifications();
      await _initializeFirebaseMessaging();

      AppResources.log('NotificationManager: Initialized successfully');
    } catch (e, stackTrace) {
      AppResources.log('NotificationManager: Initialization error: $e');
      AppResources.log('Stack trace: $stackTrace');
    }

    return this;
  }

  /// Initializes local notifications for Android and iOS
  Future<void> _initializeLocalNotifications() async {
    if (!isSupported) return;

    try {
      if (PlatformDetector.isDesktop) {
        await localNotifier.setup(
          appName: 'AppResources',
          shortcutPolicy: ShortcutPolicy.requireCreate,
        );
        AppResources.log('NotificationManager: Desktop local_notifier initialized');
        return;
      }

      const AndroidInitializationSettings initializationSettingsAndroid =
          AndroidInitializationSettings('ic_zap_notification');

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
              AppResources.log('Error parsing notification payload: $e');
            }
          }
        },
      );

      AppResources.log('NotificationManager: Local notifications initialized');
    } catch (e) {
      AppResources.log(
          'NotificationManager: Local notification initialization error: $e');
      rethrow;
    }
  }

  /// Handles notification data and invokes the callback if set
  void _handleMessageData(NotificationPayload payload) {
    try {
      AppResources.log(
          'NotificationManager: Handling message payload: ${payload.toJson()}');
      _onMessageDataReceived?.call(payload);
    } catch (e) {
      AppResources.log('NotificationManager: Error handling message data: $e');
    }
  }

  /// Cleanup method to be called on logout or service disposal
  void cleanup() {
    _cachedToken = null;
    _onMessageDataReceived = null;
    AppResources.log('NotificationManager: Cleaned up');
  }
}
