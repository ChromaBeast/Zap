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
    fallbackVisualState: nextState.visualState,
  );

  await service._localNotifications.show(
    id: notificationId,
    title: nextState.title,
    body: nextState.progress == null
        ? nextState.body
        : _progressBody(nextState.body, nextState.progress!),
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
  required _TransferNotificationVisualState fallbackVisualState,
}) async {
  final resolvedState = state?.visualState ?? fallbackVisualState;
  final largeIcon = resolvedState == _TransferNotificationVisualState.complete
      ? await _NotificationIconFactory.completeLargeIcon()
      : await _NotificationIconFactory.inProgressLargeIcon(
          frame: state?.animationFrame ?? 0,
          progress: progress,
        );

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
    showProgress: progress != null || indeterminate,
    maxProgress: 100,
    progress: progress == null ? 0 : (progress * 100).round(),
    indeterminate: indeterminate,
    color: resolvedState == _TransferNotificationVisualState.complete
        ? const ui.Color(0xFF17A34A)
        : const ui.Color(0xFF2563EB),
    largeIcon: largeIcon,
    subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
  );
}
