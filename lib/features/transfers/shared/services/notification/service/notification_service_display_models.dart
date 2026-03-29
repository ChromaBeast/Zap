part of '../notification_service.dart';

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
          ? '${payload.filename} is ready to receive'
          : isTransferActivity
              ? payload.isComplete
                  ? 'Transfer complete'
                  : payload.isDownload
                      ? 'Receiving transfer'
                      : 'Sending transfer'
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
}

class _TransferNotificationState {
  const _TransferNotificationState({
    required this.transferId,
    required this.title,
    required this.body,
    required this.payload,
    required this.isDownload,
    required this.progress,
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
  final double? progress;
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
    double? progress,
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
      progress: progress ?? this.progress,
      ongoing: ongoing ?? this.ongoing,
      indeterminate: indeterminate ?? this.indeterminate,
      visualState: visualState ?? this.visualState,
      timestampMs: timestampMs ?? this.timestampMs,
      animationFrame: animationFrame ?? this.animationFrame,
    );
  }
}
