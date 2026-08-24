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
    'zap_transfers',
    'File transfers',
    channelDescription: 'Notifications for incoming file transfers',
    importance: Importance.max,
    priority: Priority.high,
    onlyAlertOnce: true,
    showWhen: true,
    sound: const RawResourceAndroidNotificationSound('zap_request'),
    color: const ui.Color(0xFF2563EB),
    largeIcon: await _NotificationIconFactory.requestLargeIcon(),
    actions: includeActions ? _transferRequestActions : null,
  );
}

Future<AndroidNotificationDetails> _buildDefaultAndroidMessageDetails() async {
  return AndroidNotificationDetails(
    'zap_messages',
    'Zap updates',
    channelDescription: 'General Zap notifications',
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
    showsUserInterface: false,
    cancelNotification: false,
  ),
  AndroidNotificationAction(
    NotificationService.declineTransferActionId,
    'Decline',
    showsUserInterface: false,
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
              : 'Zap');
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
              : 'Open Zap to view this update');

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
    this.lastPostedProgress,
    this.lastPostedStage,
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
  final double? lastPostedProgress;
  final TransferNotificationStage? lastPostedStage;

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
    double? lastPostedProgress,
    TransferNotificationStage? lastPostedStage,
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
      lastPostedProgress: lastPostedProgress ?? this.lastPostedProgress,
      lastPostedStage: lastPostedStage ?? this.lastPostedStage,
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

