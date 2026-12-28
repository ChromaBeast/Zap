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
        if (defaultTargetPlatform == TargetPlatform.android) {
          // On Android both buttons run in the background handler. One that
          // arrives here came through the exported activity, where any app can
          // send it, so it only opens the request for the user to decide.
          _handleNotificationMessageData(this, payload, restoreContext: true);
          return;
        }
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
          try {
            await cancelTransferNotification(transferId);
          } catch (error) {
            // Dismissal is cosmetic; the transfer must still be cancelled.
            Zap.log(
                'NotificationService: dismiss before cancel failed: $error');
          }
          final cancelled = await _cancelRouter?.cancel(transferId) ?? false;
          if (!cancelled) {
            Zap.log('NotificationService: no transport owns $transferId');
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
