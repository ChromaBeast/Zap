import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_payload.dart';
import 'package:zap/features/transfers/shared/services/notification/notification_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/cancel/transfer_cancel_router.dart';

import '../../../../../shared/get_storage_test_support.dart';

class _Plugin implements FlutterLocalNotificationsPlugin {
  final cancelledIds = <int>[];

  @override
  Future<void> cancel({required int id, String? tag}) async =>
      cancelledIds.add(id);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A [NotificationService] wired to [router], as the app binding wires it.
Future<NotificationService> notificationServiceWith(
  TransferCancelRouter router,
) async {
  return NotificationService(
    localNotifications: _Plugin(),
    storage: await initTestStorage('notification_cancel_test'),
    skipPlatformInitializationForTesting: true,
    cancelRouter: router,
  );
}

/// Simulates the user tapping Cancel on [transferId]'s progress notification.
Future<void> tapNotificationCancel(
  NotificationService service,
  String transferId, {
  bool isDownload = false,
}) {
  final payload = TransferActivityNotificationPayload.fromTransfer(
    transferId: transferId,
    fileName: 'file',
    isDownload: isDownload,
    kind: TransferActivityNotificationKind.progress,
  );
  return service.handleNotificationResponseForTesting(NotificationResponse(
    notificationResponseType:
        NotificationResponseType.selectedNotificationAction,
    actionId: NotificationService.cancelTransferActionId,
    payload: payload.toJsonString(),
  ));
}
