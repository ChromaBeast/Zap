part of '../notification_service.dart';

enum _TransferActionContext {
  foreground,
  background,
}

class _TransferActionResult {
  const _TransferActionResult({
    required this.handled,
    this.requiresFallback = false,
    this.error,
  });

  final bool handled;
  final bool requiresFallback;
  final Object? error;
}

Future<void> _handleNotificationBackgroundAction(
  NotificationResponse details,
) async {
  final payloadRaw = details.payload;
  if (payloadRaw == null) return;

  final payload = NotificationPayload.tryParse(payloadRaw);
  if (payload == null) return;

  final actionId = details.actionId;
  final isAction = actionId == NotificationService.acceptTransferActionId ||
      actionId == NotificationService.declineTransferActionId;
  if (!isAction) {
    return;
  }

  await GetStorage.init();

  final accept = actionId == NotificationService.acceptTransferActionId;
  final result = await _executeTransferRequestAction(
    payload: payload,
    accept: accept,
    context: _TransferActionContext.background,
  );

  if (result.requiresFallback) {
    if (accept && payload is TransferRequestNotificationPayload) {
      final receivePrefs = ReceivePreferencesService();
      final isTrusted =
          receivePrefs.trustedFriendIds.contains(payload.senderId);
      final bgReceiveEnabled = receivePrefs.backgroundReceiveEnabled;
      if (bgReceiveEnabled && isTrusted) {
        await _scheduleBackgroundAccept(payload);
        return;
      }
    }
    await _showTransferActionFallbackNotification(
      payload: payload,
      accept: accept,
    );
  }
}

Future<void> _scheduleBackgroundAccept(
  TransferRequestNotificationPayload payload,
) async {
  final job = BackgroundAcceptJob(
    requestId: payload.requestId ?? '',
    senderId: payload.senderId,
    filename: payload.filename,
    timestampMs: DateTime.now().millisecondsSinceEpoch,
  );
  BackgroundTransferJobStore().addPendingAccept(job);

  await _postBackgroundPreparingLiveUpdate(payload);

  try {
    final service = FlutterBackgroundService();
    await service.startService();
  } catch (e) {
    Zap.log(
        'NotificationService: Failed to start background transfer service: $e');
    await _showTransferActionFallbackNotification(
      payload: payload,
      accept: true,
    );
  }
}

Future<_TransferActionResult> _executeTransferRequestAction({
  required NotificationPayload payload,
  required bool accept,
  required _TransferActionContext context,
  NotificationService? service,
}) async {
  if (payload is! TransferRequestNotificationPayload) {
    return const _TransferActionResult(handled: false);
  }

  if (service != null) {
    _suppressTransferRequestUiFor(service, payload);
    await _cancelNotificationKey(service, _transferRequestKey(payload));
  }

  if (context == _TransferActionContext.foreground) {
    await focusMainShellTab(MainShellState.homeIndex);
  }

  if (!Zap.isRegistered<IncomingTransferWorkflowService>()) {
    return const _TransferActionResult(
      handled: true,
      requiresFallback: true,
    );
  }

  final workflow = Zap.find<IncomingTransferWorkflowService>();
  final request = await workflow.resolvePendingRequest(
    payload,
    attempts: context == _TransferActionContext.background
        ? 2
        : _transferRequestResolveRetryAttempts,
    delay: context == _TransferActionContext.background
        ? const Duration(milliseconds: 120)
        : _transferRequestResolveRetryDelay,
  );
  if (request == null) {
    return const _TransferActionResult(
      handled: true,
      requiresFallback: true,
    );
  }

  try {
    final actionApplied = await workflow.handleIncomingRequestAction(
      request,
      accept: accept,
      allowUiFeedback: context == _TransferActionContext.foreground,
    );
    if (!actionApplied) {
      return const _TransferActionResult(
        handled: true,
        requiresFallback: true,
      );
    }

    if (context == _TransferActionContext.foreground && !accept) {
      AppToast.info('Transfer declined');
    }

    if (context == _TransferActionContext.background && accept) {
      await _postBackgroundPreparingLiveUpdate(payload);
    }

    return const _TransferActionResult(handled: true);
  } catch (error) {
    if (context == _TransferActionContext.foreground) {
      AppToast.error(
        accept ? 'Failed to accept transfer' : 'Failed to decline transfer',
        detail: error.toString(),
      );
    }
    return _TransferActionResult(
      handled: true,
      requiresFallback: true,
      error: error,
    );
  }
}

Future<void> _postBackgroundPreparingLiveUpdate(
  TransferRequestNotificationPayload payload,
) async {
  final transferIdSeed = payload.requestId?.trim().isNotEmpty == true
      ? payload.requestId!.trim()
      : '${payload.senderId ?? 'sender'}:${payload.filename}';
  final transferId = 'req:$transferIdSeed';
  final now = DateTime.now().millisecondsSinceEpoch;

  try {
    await _liveUpdatesChannel
        .invokeMethod<void>('upsertLiveTransfer', <String, dynamic>{
      'transferId': transferId,
      'title': payload.filename,
      'body': 'Preparing transfer',
      'indeterminate': true,
      'ongoing': true,
      'shortCriticalText': 'Prep',
      'whenEpochMs': now,
    });
  } catch (error) {
    Zap.log(
        'NotificationService: Unable to post background live update: $error');
  }
}

Future<void> _showTransferActionFallbackNotification({
  required NotificationPayload payload,
  required bool accept,
}) async {
  final localNotifications = FlutterLocalNotificationsPlugin();
  const settings = InitializationSettings(
    android: AndroidInitializationSettings('ic_zap_notification'),
    iOS: DarwinInitializationSettings(),
  );
  await localNotifications.initialize(settings: settings);

  final transferPayload =
      payload is TransferRequestNotificationPayload ? payload : null;
  final title = transferPayload?.filename ?? 'Transfer request';
  final body = accept
      ? 'Open Zap to continue accepting this transfer.'
      : 'Open Zap to finish declining this request.';
  final idSeed = transferPayload?.requestId?.trim().isNotEmpty == true
      ? transferPayload!.requestId!
      : title;
  final id = ('fallback:$idSeed').hashCode & 0x7fffffff;

  await localNotifications.show(
    id: id,
    title: title,
    body: body,
    notificationDetails: const NotificationDetails(
      android: AndroidNotificationDetails(
        'zap_transfers',
        'File transfers',
        channelDescription: 'Notifications for incoming file transfers',
        importance: Importance.high,
        priority: Priority.high,
        onlyAlertOnce: true,
      ),
    ),
    payload: payload.toJsonString(),
  );
}
