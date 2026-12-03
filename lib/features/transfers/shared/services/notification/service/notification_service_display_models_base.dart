part of '../notification_service.dart';

Future<AndroidNotificationDetails> _buildTransferRequestAndroidDetails({
  required bool includeActions,
  bool playSound = true,
}) async {
  return AndroidNotificationDetails(
    ZapNotificationChannels.requests,
    AppCopy.text('uic07e2bc4'),
    channelDescription: AppCopy.text('ui4d2c3701'),
    importance: Importance.high,
    priority: Priority.high,
    category: AndroidNotificationCategory.message,
    visibility: NotificationVisibility.private,
    onlyAlertOnce: true,
    showWhen: true,
    playSound: playSound,
    color: _notificationAccent,
    subText: AppCopy.text('ui67dde974'),
    actions: includeActions ? _transferRequestActions() : null,
  );
}

Future<AndroidNotificationDetails> _buildDefaultAndroidMessageDetails() async {
  return AndroidNotificationDetails(
    ZapNotificationChannels.updates,
    AppCopy.text('ui682e977'),
    channelDescription: AppCopy.text('uid5e1cfac'),
    importance: Importance.defaultImportance,
    priority: Priority.defaultPriority,
    onlyAlertOnce: true,
    showWhen: true,
    color: _notificationAccent,
  );
}

List<AndroidNotificationAction> _transferRequestActions() =>
    <AndroidNotificationAction>[
      AndroidNotificationAction(
        NotificationService.acceptTransferActionId,
        AppCopy.text('ui50b26149'),
        showsUserInterface: false,
        cancelNotification: false,
      ),
      AndroidNotificationAction(
        NotificationService.declineTransferActionId,
        AppCopy.text('ui58eaef39'),
        showsUserInterface: false,
        cancelNotification: true,
      ),
    ];

/// Local copy wins over the push's own alert text so requests follow the app
/// language; the server's English alert is only a fallback for unknown types.
_ResolvedNotificationPresentation _resolveNotificationPresentation({
  required RemoteMessage message,
  required NotificationPayload? payload,
}) {
  if (payload is TransferRequestNotificationPayload) {
    final sender = payload.senderName.trim();
    return _ResolvedNotificationPresentation(
      title: sender.isEmpty
          ? AppCopy.text('uia20e7220')
          : AppCopy.text('ui75655f13', [sender]),
      body: payload.filename,
    );
  }
  if (payload is TransferActivityNotificationPayload) {
    final stage = payload.isComplete
        ? TransferNotificationStage.completed
        : TransferNotificationStage.transferring;
    return _ResolvedNotificationPresentation(
      title: payload.fileName,
      body: _transferStageHeadline(stage, payload.isDownload)!,
    );
  }
  return _ResolvedNotificationPresentation(
    title: message.notification?.title ?? AppCopy.text('uife2079dc'),
    body: message.notification?.body ?? AppCopy.text('ui8877d311'),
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
