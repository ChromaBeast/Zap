part of '../notification_manager.dart';

extension NotificationManagerDisplay on NotificationManager {
  /// Shows a local notification with the given title, body, and optional payload
  ///
  /// On platforms without notification support, falls back to in-app status
  Future<void> showNotification({
    required String title,
    required String body,
    NotificationPayload? payload,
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
              _handleMessageData(payload);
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
        payload: payload?.toJsonString(),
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
    AppToast.info(message);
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
        payload: NotificationPayload.tryParse(message.data)?.toJsonString(),
      );
    } catch (e) {
      Get.log('NotificationManager: Error showing FCM notification: $e');
    }
  }
}
