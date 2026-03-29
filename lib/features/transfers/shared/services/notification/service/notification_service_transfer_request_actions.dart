part of '../notification_service.dart';

extension NotificationServiceTransferRequestActions on NotificationService {
  Future<void> _handleNotificationResponse(NotificationResponse details) async {
    if (details.payload == null) return;

    try {
      final payload = NotificationPayload.tryParse(details.payload!);
      if (payload == null) return;

      final actionId = details.actionId;
      if (actionId == NotificationService.acceptTransferActionId ||
          actionId == NotificationService.declineTransferActionId) {
        await _handleTransferRequestAction(
          this,
          payload,
          accept: actionId == NotificationService.acceptTransferActionId,
        );
        return;
      }

      _handleNotificationMessageData(
        this,
        payload,
        restoreContext: true,
      );
    } catch (e) {
      Get.log('NotificationService: Failed to parse payload: $e');
    }
  }
}

Future<TransferRequest?> _resolvePendingRequest(
  NotificationService service,
  TransferRequestNotificationPayload payload, {
  int attempts = 1,
  Duration delay = Duration.zero,
}) async {
  if (!Get.isRegistered<IncomingTransferWorkflowService>()) {
    return null;
  }
  return Get.find<IncomingTransferWorkflowService>().resolvePendingRequest(
    payload,
    attempts: attempts,
    delay: delay,
  );
}

Future<void> _handleTransferRequestAction(
  NotificationService service,
  NotificationPayload payload, {
  required bool accept,
}) async {
  if (payload is! TransferRequestNotificationPayload) {
    _handleNotificationMessageData(
      service,
      payload,
      restoreContext: true,
    );
    return;
  }

  _suppressTransferRequestUiFor(service, payload);
  await focusMainShellTab(MainController.homeIndex);
  await _cancelNotificationKey(service, _transferRequestKey(payload));

  final request = await _resolvePendingRequest(
    service,
    payload,
    attempts: _transferRequestResolveRetryAttempts,
    delay: _transferRequestResolveRetryDelay,
  );
  if (request == null) {
    AppToast.info('Transfer request is no longer available');
    return;
  }

  try {
    if (!Get.isRegistered<IncomingTransferWorkflowService>()) {
      AppToast.error('Transfer workflow unavailable');
      return;
    }
    await Get.find<IncomingTransferWorkflowService>()
        .handleIncomingRequestAction(
      request,
      accept: accept,
    );
    if (!accept) {
      AppToast.info('Transfer declined');
    }
  } catch (e) {
    AppToast.error(
      accept ? 'Failed to accept transfer' : 'Failed to decline transfer',
      detail: e.toString(),
    );
  }
}
