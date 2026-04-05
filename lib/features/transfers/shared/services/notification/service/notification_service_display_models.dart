part of '../notification_service.dart';

enum TransferNotificationStage {
  request,
  preparing,
  connecting,
  waiting,
  transferring,
  resuming,
  finalizing,
  completed,
  skipped,
  failed,
  cancelled,
  neutral,
}

Future<AndroidNotificationDetails> _buildTransferRequestAndroidDetails({
  required bool includeActions,
}) async {
  return AndroidNotificationDetails(
    'unishare_transfers',
    'File Transfers',
    channelDescription: 'Notifications for incoming file transfers',
    importance: Importance.max,
    priority: Priority.high,
    onlyAlertOnce: true,
    showWhen: true,
    color: const ui.Color(0xFF2563EB),
    largeIcon: await _NotificationIconFactory.requestLargeIcon(),
    actions: includeActions ? _transferRequestActions : null,
  );
}

Future<AndroidNotificationDetails> _buildDefaultAndroidMessageDetails() async {
  return AndroidNotificationDetails(
    'unishare_messages',
    'UniShare Updates',
    channelDescription: 'General UniShare notifications',
    importance: Importance.high,
    priority: Priority.high,
    onlyAlertOnce: true,
    showWhen: true,
    color: const ui.Color(0xFF2563EB),
    largeIcon: await _NotificationIconFactory.requestLargeIcon(),
  );
}

const List<AndroidNotificationAction> _transferRequestActions =
    <AndroidNotificationAction>[
  AndroidNotificationAction(
    NotificationService.acceptTransferActionId,
    'Accept',
    showsUserInterface: true,
    cancelNotification: true,
  ),
  AndroidNotificationAction(
    NotificationService.declineTransferActionId,
    'Decline',
    showsUserInterface: true,
    cancelNotification: true,
  ),
];

_ResolvedNotificationPresentation _resolveNotificationPresentation({
  required RemoteMessage message,
  required NotificationPayload? payload,
}) {
  final isTransferRequest = payload is TransferRequestNotificationPayload;
  final isTransferActivity = payload is TransferActivityNotificationPayload;
  final title = message.notification?.title ??
      (isTransferRequest
          ? payload.senderName
          : isTransferActivity
              ? payload.fileName
              : 'UniShare');
  final body = message.notification?.body ??
      (isTransferRequest
          ? 'Action needed: review ${payload.filename}'
          : isTransferActivity
              ? payload.isComplete
                  ? payload.isDownload
                      ? 'Saved on this device'
                      : 'Saved on recipient device'
                  : payload.isDownload
                      ? 'Transfer active on this device'
                      : 'Transfer active to recipient'
              : 'Open UniShare to view this update');

  return _ResolvedNotificationPresentation(
    title: title,
    body: body,
  );
}

class _ResolvedNotificationPresentation {
  const _ResolvedNotificationPresentation({
    required this.title,
    required this.body,
  });

  final String title;
  final String body;
}

enum _TransferNotificationVisualState {
  inProgress,
  complete,
  warning,
  error,
}

class _TransferNotificationState {
  const _TransferNotificationState({
    required this.transferId,
    required this.title,
    required this.body,
    required this.payload,
    required this.isDownload,
    required this.stage,
    required this.progress,
    required this.detail,
    required this.ongoing,
    required this.indeterminate,
    required this.visualState,
    required this.timestampMs,
    required this.animationFrame,
  });

  final String transferId;
  final String title;
  final String body;
  final NotificationPayload? payload;
  final bool isDownload;
  final TransferNotificationStage stage;
  final double? progress;
  final String? detail;
  final bool ongoing;
  final bool indeterminate;
  final _TransferNotificationVisualState visualState;
  final int timestampMs;
  final int animationFrame;

  _TransferNotificationState copyWith({
    String? title,
    String? body,
    NotificationPayload? payload,
    bool? isDownload,
    TransferNotificationStage? stage,
    double? progress,
    String? detail,
    bool? ongoing,
    bool? indeterminate,
    _TransferNotificationVisualState? visualState,
    int? timestampMs,
    int? animationFrame,
  }) {
    return _TransferNotificationState(
      transferId: transferId,
      title: title ?? this.title,
      body: body ?? this.body,
      payload: payload ?? this.payload,
      isDownload: isDownload ?? this.isDownload,
      stage: stage ?? this.stage,
      progress: progress ?? this.progress,
      detail: detail ?? this.detail,
      ongoing: ongoing ?? this.ongoing,
      indeterminate: indeterminate ?? this.indeterminate,
      visualState: visualState ?? this.visualState,
      timestampMs: timestampMs ?? this.timestampMs,
      animationFrame: animationFrame ?? this.animationFrame,
    );
  }
}

class _ResolvedTransferNotificationAppearance {
  const _ResolvedTransferNotificationAppearance({
    required this.stage,
    required this.visualState,
    required this.color,
    required this.body,
    required this.bigText,
    required this.summaryText,
    required this.subText,
    required this.progressText,
    required this.showNumericProgress,
    required this.usesIndeterminateProgress,
  });

  final TransferNotificationStage stage;
  final _TransferNotificationVisualState visualState;
  final ui.Color color;
  final String body;
  final String bigText;
  final String summaryText;
  final String subText;
  final String progressText;
  final bool showNumericProgress;
  final bool usesIndeterminateProgress;
}

TransferNotificationStage _inferTransferNotificationStage({
  required String body,
  required bool ongoing,
  required bool indeterminate,
  required bool showCompleteIcon,
  required double? progress,
}) {
  if (showCompleteIcon) {
    return TransferNotificationStage.completed;
  }
  final normalized = body.trim().toLowerCase();
  if (normalized.contains('action needed') ||
      normalized.contains('incoming file request') ||
      normalized.contains('ready to receive')) {
    return TransferNotificationStage.request;
  }
  if (normalized.contains('failed') ||
      normalized.contains('could not') ||
      normalized.contains('error')) {
    return TransferNotificationStage.failed;
  }
  if (normalized.contains('cancel')) {
    return TransferNotificationStage.cancelled;
  }
  if (normalized.contains('skip')) {
    return TransferNotificationStage.skipped;
  }
  if (normalized.contains('finaliz') ||
      normalized.contains('saving') ||
      normalized.contains('save confirmation') ||
      normalized.contains('receiver')) {
    return TransferNotificationStage.finalizing;
  }
  if (normalized.contains('resum')) {
    return TransferNotificationStage.resuming;
  }
  if (normalized.contains('wait') ||
      normalized.contains('approval') ||
      normalized.contains('accept')) {
    return TransferNotificationStage.waiting;
  }
  if (normalized.contains('connect')) {
    return TransferNotificationStage.connecting;
  }
  if (normalized.contains('prepar') ||
      normalized.contains('integrity') ||
      normalized.contains('request')) {
    return TransferNotificationStage.preparing;
  }
  if (normalized.contains('completed') ||
      normalized.contains('saved') ||
      normalized.contains('success')) {
    return TransferNotificationStage.completed;
  }
  if (progress != null && progress > 0) {
    return TransferNotificationStage.transferring;
  }
  if (ongoing || indeterminate) {
    return TransferNotificationStage.preparing;
  }
  return TransferNotificationStage.neutral;
}

_ResolvedTransferNotificationAppearance _resolveTransferNotificationAppearance({
  required String body,
  required String? detail,
  required bool isDownload,
  required bool ongoing,
  required bool indeterminate,
  required bool showCompleteIcon,
  required double? progress,
  TransferNotificationStage? stage,
}) {
  final resolvedStage = stage ??
      _inferTransferNotificationStage(
        body: body,
        ongoing: ongoing,
        indeterminate: indeterminate,
        showCompleteIcon: showCompleteIcon,
        progress: progress,
      );
  final baseBody = body.trim().isEmpty ? 'Transfer update' : body.trim();
  final baseBigText = detail == null || detail.trim().isEmpty
      ? baseBody
      : '$baseBody\n${detail.trim()}';

  switch (resolvedStage) {
    case TransferNotificationStage.request:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFF1D4ED8),
        body: baseBody,
        bigText: baseBigText,
        summaryText: 'Action needed on this device',
        subText: 'Incoming request',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.preparing:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFB45309),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload ? 'Preparing to receive' : 'Preparing to send',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: ongoing || indeterminate,
      );
    case TransferNotificationStage.connecting:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFB45309),
        body: baseBody,
        bigText: baseBigText,
        summaryText:
            isDownload ? 'Connecting to sender' : 'Connecting to recipient',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: true,
      );
    case TransferNotificationStage.waiting:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFCA8A04),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Accepted. Waiting for sender'
            : 'Waiting for approval',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: true,
      );
    case TransferNotificationStage.transferring:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.inProgress,
        color: const ui.Color(0xFF0F766E),
        body: baseBody,
        bigText: baseBigText,
        summaryText:
            isDownload ? 'Receiving on this device' : 'Sending to recipient',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.resuming:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.inProgress,
        color: const ui.Color(0xFF0F766E),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload ? 'Resuming receive' : 'Resuming send',
        subText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.finalizing:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFFD97706),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Saving to this device'
            : 'Waiting for recipient save confirmation',
        subText: isDownload ? 'Finalizing receive' : 'Finalizing send',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: true,
      );
    case TransferNotificationStage.completed:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.complete,
        color: const ui.Color(0xFF15803D),
        body: baseBody,
        bigText: baseBigText,
        summaryText:
            isDownload ? 'Saved on this device' : 'Saved on recipient device',
        subText: 'Transfer complete',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.skipped:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFF64748B),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Existing file kept on this device'
            : 'Recipient kept the existing file',
        subText: 'Transfer skipped',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.failed:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.error,
        color: const ui.Color(0xFFB91C1C),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload
            ? 'Could not save on this device'
            : 'Recipient could not save the file',
        subText: 'Transfer failed',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.cancelled:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.warning,
        color: const ui.Color(0xFF6B7280),
        body: baseBody,
        bigText: baseBigText,
        summaryText: 'Transfer cancelled',
        subText: 'Transfer stopped',
        progressText: baseBody,
        showNumericProgress: false,
        usesIndeterminateProgress: false,
      );
    case TransferNotificationStage.neutral:
      return _ResolvedTransferNotificationAppearance(
        stage: resolvedStage,
        visualState: _TransferNotificationVisualState.inProgress,
        color: const ui.Color(0xFF2563EB),
        body: baseBody,
        bigText: baseBigText,
        summaryText: isDownload ? 'Incoming transfer' : 'Outgoing transfer',
        subText: 'Transfer update',
        progressText: progress == null || baseBody.contains('%')
            ? baseBody
            : _progressBody(baseBody, progress),
        showNumericProgress: progress != null && ongoing,
        usesIndeterminateProgress: indeterminate,
      );
  }
}
