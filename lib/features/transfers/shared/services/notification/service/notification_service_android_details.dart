part of '../notification_service.dart';

const Duration _transferProgressFlushDelay = Duration(milliseconds: 1100);

/// Progress posts are throttled to one per second. When an update is dropped,
/// post the latest state once the window passes so the bar never sticks.
void _scheduleTransferProgressFlush(
  NotificationService service,
  String transferId,
) {
  if (defaultTargetPlatform != TargetPlatform.android) return;
  service._transferProgressFlushTimers.putIfAbsent(
    transferId,
    () => Timer(_transferProgressFlushDelay, () {
      service._transferProgressFlushTimers.remove(transferId);
      unawaited(_flushTransferNotification(service, transferId));
    }),
  );
}

Future<void> _flushTransferNotification(
  NotificationService service,
  String transferId,
) async {
  final state = service._transferNotificationsById[transferId];
  if (state == null || !state.ongoing) return;
  if (state.lastPostedProgress == state.progress &&
      state.lastPostedStage == state.stage) {
    return;
  }

  final appearance = _resolveTransferNotificationAppearance(
    body: state.body,
    detail: state.detail,
    isDownload: state.isDownload,
    ongoing: state.ongoing,
    indeterminate: state.indeterminate,
    showCompleteIcon: false,
    progress: state.progress,
    stage: state.stage,
  );
  final androidDetails = await _buildAndroidTransferNotificationDetails(
    state,
    progress: state.progress,
    ongoing: state.ongoing,
    indeterminate: state.indeterminate,
    isDownload: state.isDownload,
    appearance: appearance,
  );

  // The transfer may have finished while details were built; never overwrite
  // its terminal notification with a stale progress post.
  final latest = service._transferNotificationsById[transferId];
  if (latest == null || !latest.ongoing) return;
  service._transferNotificationsById[transferId] = latest.copyWith(
    lastPostedProgress: state.progress,
    lastPostedStage: state.stage,
  );
  service._lastTransferNotificationPostTimeMs[transferId] =
      DateTime.now().millisecondsSinceEpoch;
  await service._localNotifications.show(
    id: _notificationIdForKey(service, _transferNotificationKey(transferId)),
    title: state.title,
    body: appearance.progressText,
    notificationDetails: NotificationDetails(android: androidDetails),
    payload: state.payload?.toJsonString(),
  );
}

void _stopTransferNotificationAnimation(
  NotificationService service,
  String transferId, {
  bool clearState = true,
}) {
  service._transferProgressFlushTimers.remove(transferId)?.cancel();
  if (clearState) {
    service._transferNotificationsById.remove(transferId);
    service._lastTransferNotificationPostTimeMs.remove(transferId);
  }
}

/// Android layout for one transfer: progress runs silently on its own
/// channel; finished and failed results alert once and bundle together.
Future<AndroidNotificationDetails> _buildAndroidTransferNotificationDetails(
  _TransferNotificationState? state, {
  required double? progress,
  required bool ongoing,
  required bool indeterminate,
  required bool isDownload,
  required _ResolvedTransferNotificationAppearance appearance,
}) async {
  final stage = appearance.stage;
  final isRequest = stage == TransferNotificationStage.request;
  final isResult = !ongoing && !isRequest;
  final largeIcon = switch (state?.visualState ?? appearance.visualState) {
    _TransferNotificationVisualState.complete when isResult =>
      await _NotificationIconFactory.completeLargeIcon(),
    _TransferNotificationVisualState.error =>
      await _NotificationIconFactory.errorLargeIcon(),
    _ => null,
  };
  final showProgress = ongoing &&
      (appearance.showNumericProgress || appearance.usesIndeterminateProgress);
  final resolvedProgress = appearance.showNumericProgress && progress != null
      ? (progress.clamp(0.0, 1.0) * 100).round()
      : 0;

  final actions = _androidTransferActions(stage, ongoing: ongoing);
  final (channelId, channelName, channelDescription) =
      _androidTransferChannel(isRequest: isRequest, ongoing: ongoing);

  return AndroidNotificationDetails(
    channelId,
    channelName,
    channelDescription: channelDescription,
    importance: isRequest
        ? Importance.high
        : ongoing
            ? Importance.low
            : Importance.defaultImportance,
    priority: isRequest
        ? Priority.high
        : ongoing
            ? Priority.low
            : Priority.defaultPriority,
    category: ongoing
        ? AndroidNotificationCategory.progress
        : stage == TransferNotificationStage.failed
            ? AndroidNotificationCategory.error
            : null,
    ongoing: ongoing,
    onlyAlertOnce: true,
    autoCancel: !ongoing,
    showWhen: true,
    when: state?.timestampMs,
    styleInformation: BigTextStyleInformation(
      appearance.bigText,
      contentTitle: state?.title,
      summaryText: appearance.summaryText,
    ),
    showProgress: showProgress,
    maxProgress: 100,
    progress: resolvedProgress,
    indeterminate: showProgress && appearance.usesIndeterminateProgress,
    color: appearance.color,
    largeIcon: largeIcon,
    subText: appearance.subText,
    groupKey: isResult ? ZapNotificationChannels.resultsGroupKey : null,
    groupAlertBehavior: GroupAlertBehavior.children,
    actions: actions,
  );
}

/// Request: accept/decline; progress: cancel; completed: open; else none.
List<AndroidNotificationAction>? _androidTransferActions(
  TransferNotificationStage stage, {
  required bool ongoing,
}) {
  if (stage == TransferNotificationStage.request) {
    return _transferRequestActions();
  } else if (ongoing) {
    return <AndroidNotificationAction>[
      AndroidNotificationAction(
        NotificationService.cancelTransferActionId,
        AppCopy.text('ui35afca3b'),
        // Cancellation must run in the isolate that owns the active transports.
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ];
  } else if (stage == TransferNotificationStage.completed) {
    return <AndroidNotificationAction>[
      AndroidNotificationAction(
        NotificationService.openFileActionId,
        AppCopy.text('ui79d04770'),
        showsUserInterface: true,
        cancelNotification: true,
      ),
    ];
  } else {
    return null;
  }
}

/// Requests alert on their own channel; progress runs silently; results
/// alert once.
(String, String, String) _androidTransferChannel({
  required bool isRequest,
  required bool ongoing,
}) {
  return isRequest
      ? (
          ZapNotificationChannels.requests,
          AppCopy.text('uic07e2bc4'),
          AppCopy.text('ui4d2c3701'),
        )
      : ongoing
          ? (
              ZapNotificationChannels.progress,
              AppCopy.text('ui84605b6d'),
              AppCopy.text('ui5be345b4'),
            )
          : (
              ZapNotificationChannels.results,
              AppCopy.text('ui1d2c3b8b'),
              AppCopy.text('uif92c11a3'),
            );
}

/// Posts (or refreshes) the silent summary that bundles finished transfers.
/// Android hides it while only one result is showing and removes it with the
/// last one.
Future<void> _postTransferResultsSummary(NotificationService service) async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return;
  try {
    await service._localNotifications.show(
      id: _deterministicNotificationId('transfer_results_summary'),
      title: AppCopy.text('ui1d2c3b8b'),
      body: AppCopy.text('ui1d2c3b8b'),
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          ZapNotificationChannels.results,
          AppCopy.text('ui1d2c3b8b'),
          channelDescription: AppCopy.text('uif92c11a3'),
          groupKey: ZapNotificationChannels.resultsGroupKey,
          setAsGroupSummary: true,
          groupAlertBehavior: GroupAlertBehavior.children,
          onlyAlertOnce: true,
          autoCancel: true,
          color: _notificationAccent,
        ),
      ),
    );
  } catch (error) {
    Zap.log('NotificationService: results summary failed: $error');
  }
}
