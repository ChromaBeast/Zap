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
  final currentState = service._transferNotificationsById[transferId];
  if (currentState == null || !currentState.ongoing) {
    _stopTransferNotificationAnimation(service, transferId);
    return;
  }

  final nextState = currentState.copyWith(
    animationFrame: currentState.animationFrame + 1,
  );
  service._transferNotificationsById[transferId] = nextState;
  final notificationId =
      _notificationIdForKey(service, _transferNotificationKey(transferId));
  final androidDetails = await _buildAndroidTransferNotificationDetails(
    nextState,
    progress: nextState.progress,
    ongoing: nextState.ongoing,
    indeterminate: nextState.indeterminate,
    isDownload: nextState.isDownload,
    appearance: _resolveTransferNotificationAppearance(
      body: nextState.body,
      detail: nextState.detail,
      isDownload: nextState.isDownload,
      ongoing: nextState.ongoing,
      indeterminate: nextState.indeterminate,
      showCompleteIcon:
          nextState.visualState == _TransferNotificationVisualState.complete,
      progress: nextState.progress,
      stage: nextState.stage,
    ),
  );

  await service._localNotifications.show(
    id: notificationId,
    title: nextState.title,
    body: _resolveTransferNotificationAppearance(
      body: nextState.body,
      detail: nextState.detail,
      isDownload: nextState.isDownload,
      ongoing: nextState.ongoing,
      indeterminate: nextState.indeterminate,
      showCompleteIcon:
          nextState.visualState == _TransferNotificationVisualState.complete,
      progress: nextState.progress,
      stage: nextState.stage,
    ).progressText,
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

  return AndroidNotificationDetails(
    'unishare_transfers_manual',
    'Manual Transfers',
    channelDescription: 'Notifications for manual file transfers',
    importance: Importance.max,
    priority: Priority.high,
    ongoing: ongoing,
    onlyAlertOnce: true,
    autoCancel: !ongoing,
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
  );
}
