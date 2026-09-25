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
        await _executeTransferRequestAction(
          payload: payload,
          accept: actionId == NotificationService.acceptTransferActionId,
          context: _TransferActionContext.foreground,
          service: this,
        );
        return;
      }

      if (actionId == NotificationService.cancelTransferActionId) {
        if (payload is TransferActivityNotificationPayload) {
          final transferId = payload.transferId;
          await cancelTransferNotification(transferId);
          if (Zap.isRegistered<TransferStateManager>()) {
            await Zap.find<TransferStateManager>().cancelTransfer(transferId);
          }
        }
        return;
      }

      if (actionId == NotificationService.openFileActionId) {
        _handleNotificationMessageData(
          this,
          payload,
          restoreContext: true,
        );
        return;
      }

      _handleNotificationMessageData(
        this,
        payload,
        restoreContext: true,
      );
    } catch (e) {
      Zap.log('NotificationService: Failed to parse payload: $e');
    }
  }
}
