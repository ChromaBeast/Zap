part of '../notification_service.dart';

void _ensureTransferNotificationAnimation(
  NotificationService service,
  String transferId,
) {
  if (defaultTargetPlatform != TargetPlatform.android) {
    return;
  }

  service._transferNotificationAnimationTimers.putIfAbsent(
    transferId,
    () => Timer.periodic(_transferIconAnimationInterval, (_) {
      unawaited(_advanceTransferNotificationAnimation(service, transferId));
    }),
  );
}

Future<void> _advanceTransferNotificationAnimation(
  NotificationService service,
  String transferId,
) async {
  // Pre-await guard: bail out if transfer has already ended.
  final currentState = service._transferNotificationsById[transferId];
  if (currentState == null || !currentState.ongoing) {
    _stopTransferNotificationAnimation(service, transferId);
    return;
  }

  final nextState = currentState.copyWith(
    animationFrame: currentState.animationFrame + 1,
  );
  service._transferNotificationsById[transferId] = nextState;
  service._lastTransferNotificationPostTimeMs[transferId] =
      DateTime.now().millisecondsSinceEpoch;
  final notificationId =
      _notificationIdForKey(service, _transferNotificationKey(transferId));

  // Compute appearance once to avoid duplicate work and state-divergence risk.
  final appearance = _resolveTransferNotificationAppearance(
    body: nextState.body,
    detail: nextState.detail,
    isDownload: nextState.isDownload,
    ongoing: nextState.ongoing,
    indeterminate: nextState.indeterminate,
    showCompleteIcon:
        nextState.visualState == _TransferNotificationVisualState.complete,
    progress: nextState.progress,
    stage: nextState.stage,
  );

  final androidDetails = await _buildAndroidTransferNotificationDetails(
    nextState,
    progress: nextState.progress,
    ongoing: nextState.ongoing,
    indeterminate: nextState.indeterminate,
    isDownload: nextState.isDownload,
    appearance: appearance,
  );

  // Post-await guard: the transfer may have completed while we were building
  // the notification details. If so, skip posting to avoid overwriting the
  // terminal (complete/fail/cancel) notification that was already shown.
  final stateAfterAwait = service._transferNotificationsById[transferId];
  if (stateAfterAwait == null || !stateAfterAwait.ongoing) {
    return;
  }

  await service._localNotifications.show(
    id: notificationId,
    title: nextState.title,
    body: appearance.progressText,
    notificationDetails: NotificationDetails(android: androidDetails),
    payload: nextState.payload?.toJsonString(),
  );
}

void _stopTransferNotificationAnimation(
  NotificationService service,
  String transferId, {
  bool clearState = true,
}) {
  service._transferNotificationAnimationTimers.remove(transferId)?.cancel();
  if (clearState) {
    service._transferNotificationsById.remove(transferId);
    service._lastTransferNotificationPostTimeMs.remove(transferId);
  }
}

Future<AndroidNotificationDetails> _buildAndroidTransferNotificationDetails(
  _TransferNotificationState? state, {
  required double? progress,
  required bool ongoing,
  required bool indeterminate,
  required bool isDownload,
  required _ResolvedTransferNotificationAppearance appearance,
}) async {
  final resolvedState = state?.visualState ?? appearance.visualState;
  final largeIcon = switch (resolvedState) {
    _TransferNotificationVisualState.complete =>
      await _NotificationIconFactory.completeLargeIcon(),
    _TransferNotificationVisualState.warning =>
      await _NotificationIconFactory.warningLargeIcon(),
    _TransferNotificationVisualState.error =>
      await _NotificationIconFactory.errorLargeIcon(),
    _TransferNotificationVisualState.inProgress =>
      await _NotificationIconFactory.inProgressLargeIcon(
        frame: state?.animationFrame ?? 0,
        progress: progress,
      ),
  };
  final showProgress = appearance.showNumericProgress ||
      (appearance.usesIndeterminateProgress && ongoing);
  final resolvedProgress = appearance.showNumericProgress && progress != null
      ? (progress.clamp(0.0, 1.0) * 100).round()
      : 0;

  final List<AndroidNotificationAction>? actions;
  if (appearance.stage == TransferNotificationStage.request) {
    actions = _transferRequestActions;
  } else if (ongoing) {
    actions = const <AndroidNotificationAction>[
      AndroidNotificationAction(
        NotificationService.cancelTransferActionId,
        'Cancel',
        // Cancellation must run in the isolate that owns the active transports.
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ];
  } else if (appearance.stage == TransferNotificationStage.completed) {
    actions = const <AndroidNotificationAction>[
      AndroidNotificationAction(
        NotificationService.openFileActionId,
        'Open',
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ];
  } else {
    actions = null;
  }

  return AndroidNotificationDetails(
    'zap_transfers',
    'File transfers',
    channelDescription: 'Notifications for file transfers',
    importance: Importance.max,
    priority: Priority.high,
    ongoing: ongoing,
    onlyAlertOnce: true,
    autoCancel: !ongoing,
    timeoutAfter:
        appearance.stage == TransferNotificationStage.completed ? 5000 : null,
    showWhen: true,
    when: state?.timestampMs,
    usesChronometer: ongoing && indeterminate,
    styleInformation: BigTextStyleInformation(
      appearance.bigText,
      contentTitle: state?.title,
      summaryText: appearance.summaryText,
    ),
    showProgress: showProgress,
    maxProgress: 100,
    progress: resolvedProgress,
    indeterminate: appearance.usesIndeterminateProgress && ongoing,
    color: appearance.color,
    largeIcon: largeIcon,
    subText: appearance.subText,
    colorized: true,
    actions: actions,
  );
}
