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

      _handleNotificationMessageData(
        this,
        payload,
        restoreContext: true,
      );
    } catch (e) {
      AppResources.log('NotificationService: Failed to parse payload: $e');
    }
  }
}
