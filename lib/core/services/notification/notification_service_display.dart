part of 'notification_service.dart';

extension NotificationServiceDisplay on NotificationService {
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

      // Force a recheck so the accept/reject dialog appears even if the RTDB
      // fired while the app was backgrounded (dialog couldn't show then).
      // microtask runs after the current frame so any pending navigation settles.
      Future.microtask(() {
        try {
          Get.find<FriendShareController>().recheckPendingRequests();
        } catch (_) {}
      });

      // Heads-up banner — actual accept/reject dialog comes from FriendShareController.
      AppToast.info('$senderName wants to send you "$filename"');
    }
  }
}
