part of '../notification_service.dart';

/// Whether the notification showed all that accepting [request] would take:
/// one file, under the name the sender put on the notification. Anything more
/// needs the in-app dialog, which lists every file.
@visibleForTesting
bool notificationShowsWholeRequest(
  TransferRequestNotificationPayload shown,
  TransferRequest request,
) {
  if (request.files.length > 1) return false;
  final name = request.files.isEmpty
      ? request.fileName
      : request.files.single.fileName;
  return name == shown.filename;
}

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

  await _loadNotificationLanguage();
  await _awaitRestoredSession();
  if (_isForAnotherAccount(payload)) return;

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
    fileCount: payload.fileCount,
    totalSize: payload.totalSize,
    timestampMs: DateTime.now().millisecondsSinceEpoch,
  );
  BackgroundTransferJobStore().addPendingAccept(job);

  await _postBackgroundPreparingLiveUpdate(payload);
  // The foreground service posts on this channel; it must exist first.
  await registerZapNotificationChannels();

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

  if (_isForAnotherAccount(payload)) {
    return const _TransferActionResult(handled: true);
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
  // Resolving takes a while, and the account may have changed meanwhile.
  if (_isForAnotherAccount(payload)) {
    return const _TransferActionResult(handled: true);
  }
  if (request == null) {
    return const _TransferActionResult(
      handled: true,
      requiresFallback: true,
    );
  }
  if (accept && !notificationShowsWholeRequest(payload, request)) {
    if (service != null) await _tryShowIncomingDialogWithRetry(service);
    return _TransferActionResult(
      handled: true,
      requiresFallback: service == null,
    );
  }

  return _applyTransferRequestAction(
    workflow: workflow,
    request: request,
    payload: payload,
    accept: accept,
    context: context,
  );
}

Future<_TransferActionResult> _applyTransferRequestAction({
  required IncomingTransferWorkflowService workflow,
  required TransferRequest request,
  required TransferRequestNotificationPayload payload,
  required bool accept,
  required _TransferActionContext context,
}) async {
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
      AppToast.info(AppCopy.text('uic9854ac'));
    }

    if (context == _TransferActionContext.background && accept) {
      await _postBackgroundPreparingLiveUpdate(payload);
    }

    return const _TransferActionResult(handled: true);
  } catch (error) {
    if (context == _TransferActionContext.foreground) {
      AppToast.error(
        accept ? AppCopy.text('uidb2a1cea') : AppCopy.text('uif7b0257e'),
        detail: ErrorFeedbackMapper.toastDetail(error),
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
      'body': AppCopy.text('ui2ac7a3f9'),
      'indeterminate': true,
      'ongoing': true,
      'whenEpochMs': now,
    });
  } catch (error) {
    Zap.log(
        'NotificationService: Unable to post background live update: $error');
  }
}

/// Replaces a request's notification with one that asks to open Zap, for an
/// offer that must not be accepted without the in-app dialog.
Future<void> showOpenAppToAcceptNotification({
  required String requestId,
  required String? senderId,
  required String filename,
}) =>
    _showTransferActionFallbackNotification(
      payload: TransferRequestNotificationPayload(
        requestId: requestId,
        senderId: senderId,
        senderName: '',
        filename: filename,
      ),
      accept: true,
    );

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
  final title = transferPayload?.filename ?? AppCopy.text('ui4f748fdf');
  final body = accept ? AppCopy.text('ui183bdd3') : AppCopy.text('ui85d95242');
  // Reuse the request's own id so the follow-up replaces it in the shade.
  final id = _deterministicNotificationId(
    transferPayload != null
        ? _transferRequestKey(transferPayload)
        : 'fallback:$title',
  );

  await localNotifications.show(
    id: id,
    title: title,
    body: body,
    notificationDetails: NotificationDetails(
      android: await _buildTransferRequestAndroidDetails(includeActions: false),
      iOS: const DarwinNotificationDetails(
        threadIdentifier: _darwinRequestsThread,
      ),
    ),
    payload: payload.toJsonString(),
  );
}
