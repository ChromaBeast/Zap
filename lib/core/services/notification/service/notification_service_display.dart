part of '../notification_service.dart';

extension NotificationServiceDisplay on NotificationService {
  static const Duration _transferRequestUiSuppressionWindow =
      Duration(seconds: 10);

  int _notificationIdForKey(String key) {
    return _notificationIdsByKey.putIfAbsent(
      key,
      () => key.hashCode & 0x7fffffff,
    );
  }

  String _normalizeNotificationSegment(String value) {
    return value.trim().toLowerCase();
  }

  String _transferRequestKey(TransferRequestNotificationPayload payload) {
    if (payload.requestId != null && payload.requestId!.trim().isNotEmpty) {
      return 'transfer_request:${payload.requestId!.trim()}';
    }
    final senderId =
        _normalizeNotificationSegment(payload.senderId ?? 'unknown');
    final fileName = _normalizeNotificationSegment(payload.filename);
    return 'transfer_request:$senderId:$fileName';
  }

  String _transferNotificationKey({
    required String transferId,
  }) {
    return 'transfer:$transferId';
  }

  Future<void> _cancelNotificationKey(String key) async {
    final id = _notificationIdsByKey.remove(key);
    if (id == null) return;
    _pendingTransferRequestKeys.remove(key);
    await _localNotifications.cancel(id: id);
  }

  Future<void> _cancelPendingRequestNotificationsForFile(
      String fileName) async {
    final normalizedFileName = _normalizeNotificationSegment(fileName);
    final keysToCancel = _pendingTransferRequestKeys
        .where((key) => key.endsWith(':$normalizedFileName'))
        .toList();

    for (final key in keysToCancel) {
      await _cancelNotificationKey(key);
    }
  }

  bool _isMainShellActive() {
    if (Get.currentRoute == AppRoutes.navigation) {
      return true;
    }

    if (Get.currentRoute != AppRoutes.root) {
      return false;
    }

    if (!Get.isRegistered<AuthService>()) {
      return false;
    }

    return Get.find<AuthService>().user != null;
  }

  String _progressBody(String body, double progress) {
    final percent = (progress * 100).clamp(0, 100).round();
    return '$body ($percent%)';
  }

  void _showLocalNotification(RemoteMessage message) async {
    if (kIsWeb) return;

    final payload = NotificationPayload.tryParse(message.data);
    final notificationKey = payload is TransferRequestNotificationPayload
        ? _transferRequestKey(payload)
        : 'fcm:${message.messageId ?? message.hashCode}';
    final notificationId = _notificationIdForKey(notificationKey);
    if (payload is TransferRequestNotificationPayload) {
      _pendingTransferRequestKeys.add(notificationKey);
    }

    final androidPlatformChannelSpecifics = AndroidNotificationDetails(
      'unishare_transfers',
      'File Transfers',
      channelDescription: 'Notifications for incoming file transfers',
      importance: Importance.max,
      priority: Priority.high,
      onlyAlertOnce: true,
      showWhen: true,
      actions: payload is TransferRequestNotificationPayload
          ? <AndroidNotificationAction>[
              const AndroidNotificationAction(
                NotificationService.acceptTransferActionId,
                'Accept',
                showsUserInterface: true,
                cancelNotification: true,
              ),
              const AndroidNotificationAction(
                NotificationService.declineTransferActionId,
                'Decline',
                showsUserInterface: true,
                cancelNotification: true,
              ),
            ]
          : null,
    );

    final platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: payload is TransferRequestNotificationPayload
          ? const DarwinNotificationDetails(
              categoryIdentifier: NotificationService.transferRequestCategoryId,
            )
          : null,
    );

    await _localNotifications.show(
      id: notificationId,
      title: message.notification?.title,
      body: message.notification?.body,
      notificationDetails: platformChannelSpecifics,
      payload: jsonEncode(message.data),
    );
  }

  Future<void> showTransferNotification({
    required String title,
    required String body,
    NotificationPayload? payload,
    String? transferId,
    String? fileName,
    double? progress,
    bool ongoing = false,
    bool indeterminate = false,
  }) async {
    if (kIsWeb) return;

    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        LocalNotification notification = LocalNotification(
          title: title,
          body: progress == null ? body : _progressBody(body, progress),
        );
        notification.onClick = () {
          if (payload != null) {
            _handleMessageData(payload);
          }
        };
        await notification.show();
      } catch (e) {
        Get.log('Error showing desktop notification: $e');
      }
      return;
    }

    if (fileName != null && fileName.isNotEmpty) {
      await _cancelPendingRequestNotificationsForFile(fileName);
    }

    final notificationId = transferId != null
        ? _notificationIdForKey(
            _transferNotificationKey(transferId: transferId),
          )
        : DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final safeProgress = progress?.clamp(0.0, 1.0);

    final AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'unishare_transfers_manual',
      'Manual Transfers',
      channelDescription: 'Notifications for manual file transfers',
      importance: Importance.max,
      priority: Priority.high,
      ongoing: ongoing,
      onlyAlertOnce: true,
      autoCancel: !ongoing,
      showWhen: true,
      showProgress: safeProgress != null || indeterminate,
      maxProgress: 100,
      progress: safeProgress == null ? 0 : (safeProgress * 100).round(),
      indeterminate: indeterminate,
    );

    final NotificationDetails platformDetails =
        NotificationDetails(android: androidDetails);

    await _localNotifications.show(
      id: notificationId,
      title: title,
      body: safeProgress == null ? body : _progressBody(body, safeProgress),
      notificationDetails: platformDetails,
      payload: payload?.toJsonString(),
    );
  }

  Future<void> showTransferStartedNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
  }) async {
    await showTransferNotification(
      title: fileName,
      body: isDownload ? 'Receiving transfer' : 'Sending transfer',
      transferId: transferId,
      fileName: fileName,
      ongoing: true,
      indeterminate: true,
    );
  }

  Future<void> updateTransferProgressNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required double progress,
    String? status,
  }) async {
    final direction = isDownload ? 'Receiving transfer' : 'Sending transfer';
    await showTransferNotification(
      title: fileName,
      body: status?.isNotEmpty == true ? status! : direction,
      transferId: transferId,
      fileName: fileName,
      progress: progress,
      ongoing: progress < 1.0,
    );
  }

  Future<void> completeTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
  }) async {
    await showTransferNotification(
      title: fileName,
      body: isDownload ? 'Transfer complete' : 'Sent successfully',
      transferId: transferId,
      fileName: fileName,
      progress: 1.0,
      ongoing: false,
    );
  }

  Future<void> cancelTransferNotification(String transferId) async {
    await _cancelNotificationKey(
      _transferNotificationKey(transferId: transferId),
    );
  }

  Future<void> _handleNotificationResponse(NotificationResponse details) async {
    if (details.payload == null) return;

    try {
      final payload = NotificationPayload.tryParse(details.payload!);
      if (payload == null) return;

      final actionId = details.actionId;
      if (actionId == NotificationService.acceptTransferActionId ||
          actionId == NotificationService.declineTransferActionId) {
        await _handleTransferRequestAction(
          payload,
          accept: actionId == NotificationService.acceptTransferActionId,
        );
        return;
      }

      _handleMessageData(payload);
    } catch (e) {
      Get.log('NotificationService: Failed to parse payload: $e');
    }
  }

  Future<TransferRequest?> _resolvePendingRequest(
      TransferRequestNotificationPayload payload) async {
    _ensureIncomingControllersRegistered();
    if (Get.isRegistered<TransferRequestService>()) {
      await Get.find<TransferRequestService>().refreshPendingRequests();
    }

    final requests = Get.find<TransferRequestService>().incomingRequests;
    if (payload.requestId != null && payload.requestId!.trim().isNotEmpty) {
      for (final request in requests) {
        if (request.id == payload.requestId && request.isPending) {
          return request;
        }
      }
    }

    for (final request in requests) {
      if (!request.isPending) continue;
      final senderMatches =
          payload.senderId == null || request.senderId == payload.senderId;
      final fileName = request.files.isNotEmpty
          ? request.files.first.fileName
          : request.fileName;
      final fileMatches = fileName == payload.filename;
      if (senderMatches && fileMatches) {
        return request;
      }
    }

    return null;
  }

  Future<void> _handleTransferRequestAction(
    NotificationPayload payload, {
    required bool accept,
  }) async {
    if (payload is! TransferRequestNotificationPayload) {
      _handleMessageData(payload);
      return;
    }

    if (payload.requestId != null && payload.requestId!.trim().isNotEmpty) {
      _suppressedTransferRequestUi[payload.requestId!.trim()] = DateTime.now();
    }
    await _cancelNotificationKey(_transferRequestKey(payload));

    final request = await _resolvePendingRequest(payload);
    if (request == null) {
      AppToast.info('Request already handled');
      return;
    }

    if (!Get.isRegistered<FriendShareController>()) {
      _ensureIncomingControllersRegistered();
    }

    try {
      await Get.find<FriendShareController>().handleIncomingRequestAction(
        request,
        accept: accept,
      );
      if (!accept) {
        AppToast.info('Transfer declined');
      }
    } catch (e) {
      AppToast.error(
        accept ? 'Failed to accept transfer' : 'Failed to decline transfer',
        detail: e.toString(),
      );
    }
  }

  /// [coldStart] â€” true when called from [getInitialMessage] (app was terminated).
  /// In that case we delay briefly so [InitialBinding] can register controllers.
  void _handleMessageData(NotificationPayload payload,
      {bool coldStart = false}) {
    if (payload is TransferRequestNotificationPayload) {
      final requestId = payload.requestId?.trim();
      if (requestId != null && requestId.isNotEmpty) {
        final suppressedAt = _suppressedTransferRequestUi[requestId];
        if (suppressedAt != null) {
          final stillSuppressed = DateTime.now().difference(suppressedAt) <=
              _transferRequestUiSuppressionWindow;
          if (stillSuppressed) {
            return;
          }
          _suppressedTransferRequestUi.remove(requestId);
        }
      }

      final senderName = payload.senderName;
      final filename = payload.filename;

      Get.log('Social Nudge received for $filename from $senderName '
          '(coldStart: $coldStart)');

      // For a cold-start tap, InitialBinding fires after main() returns,
      // so controllers may not be ready yet. Give them a moment.
      final startupDelay =
          coldStart ? const Duration(seconds: 1) : Duration.zero;

      Future.delayed(startupDelay, () {
        // When the authenticated shell is already visible, show the dialog
        // in place so we do not recreate the whole page stack.
        Future.microtask(() async {
          final shownInPlace = await _tryShowIncomingDialogWithRetry(
            attempts: 1,
          );
          if (shownInPlace) {
            return;
          }

          // Navigate only when the app is not already inside the main shell.
          if (!_isMainShellActive()) {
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
