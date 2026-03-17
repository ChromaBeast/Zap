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

  /// [coldStart] — true when called from [getInitialMessage] (app was terminated).
  /// In that case we delay briefly so [InitialBinding] can register controllers.
  void _handleMessageData(Map<String, dynamic> data,
      {bool coldStart = false}) {
    if (data['type'] == 'transfer_request') {
      final senderName = data['senderName'] as String? ?? 'Someone';
      final filename = data['filename'] as String? ?? 'a file';

      Get.log('Social Nudge received for $filename from $senderName '
          '(coldStart: $coldStart)');

      // For a cold-start tap, InitialBinding fires after main() returns,
      // so controllers may not be ready yet. Give them a moment.
      final startupDelay =
          coldStart ? const Duration(seconds: 1) : Duration.zero;

      Future.delayed(startupDelay, () {
        // Navigate to home so the RTDB incomingRequests watcher has a live
        // context to show the dialog.
        final currentRoute = Get.currentRoute;
        if (currentRoute != AppRoutes.navigation) {
          Get.toNamed(AppRoutes.navigation);
        }

        // Retry dialog after navigation settles.
        Future.microtask(() => _tryShowIncomingDialogWithRetry());

        // Heads-up banner only if we still can't surface the dialog.
        Future.delayed(const Duration(seconds: 2), () async {
          final shown = await _tryShowIncomingDialogWithRetry();
          if (!shown) {
            AppToast.info('$senderName wants to send you "$filename"');
          }
        });
      });
    }
  }

  Future<bool> _tryShowIncomingDialogWithRetry({
    int attempts = 6,
    Duration delay = const Duration(milliseconds: 300),
  }) async {
    _ensureIncomingControllersRegistered();
    if (Get.isRegistered<TransferRequestService>()) {
      try {
        await Get.find<TransferRequestService>().refreshPendingRequests();
      } catch (_) {}
    }

    for (var i = 0; i < attempts; i += 1) {
      try {
        if (Get.isRegistered<FriendShareController>()) {
          final controller = Get.find<FriendShareController>();
          if (controller.promptIncomingRequestDialog()) {
            return true;
          }
        }
        if (Get.isRegistered<RemoteShareController>()) {
          final controller = Get.find<RemoteShareController>();
          if (controller.promptIncomingRequestDialog()) {
            return true;
          }
        }
      } catch (_) {}
      await Future.delayed(delay);
    }
    return false;
  }

  void _ensureIncomingControllersRegistered() {
    if (!Get.isRegistered<TransferRequestService>()) {
      Get.put(TransferRequestService(), permanent: true);
    }
    if (!Get.isRegistered<TransferProgressService>()) {
      Get.put(TransferProgressService(), permanent: true);
    }
    if (!Get.isRegistered<LocalShareController>()) {
      Get.put(LocalShareController(), permanent: true);
    }
    if (!Get.isRegistered<FriendShareController>()) {
      Get.put(FriendShareController(), permanent: true);
    }
    if (!Get.isRegistered<RemoteShareController>()) {
      Get.put(RemoteShareController(), permanent: true);
    }
  }
}
