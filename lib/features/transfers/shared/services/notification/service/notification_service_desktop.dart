part of '../notification_service.dart';

extension NotificationServiceDesktop on NotificationService {
  bool get _isDesktop =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.windows ||
          defaultTargetPlatform == TargetPlatform.linux ||
          defaultTargetPlatform == TargetPlatform.macOS);

  Future<void> _showDesktopTransferNotification({
    required String title,
    required String? detail,
    required _ResolvedTransferNotificationAppearance appearance,
    required NotificationPayload? effectivePayload,
    required String? transferId,
    required bool isTerminal,
  }) async {
    if (!_isDesktop) return;

    final key =
        transferId != null ? _transferNotificationKey(transferId) : null;

    if (key != null) {
      final existing = _desktopNotificationsById.remove(key);
      if (existing != null) {
        try {
          await existing.close();
          existing.destroy();
        } catch (_) {}
      }
    }

    if (appearance.stage == TransferNotificationStage.cancelled ||
        appearance.stage == TransferNotificationStage.skipped) {
      return;
    }

    try {
      final bodyText = detail == null || detail.trim().isEmpty
          ? appearance.progressText
          : '${appearance.progressText}\n${detail.trim()}';

      final notification = LocalNotification(
        identifier: key,
        title: title,
        body: bodyText,
        actions: appearance.stage == TransferNotificationStage.completed
            ? [
                LocalNotificationAction(text: 'Open'),
              ]
            : null,
      );

      notification.onClick = () {
        if (effectivePayload != null) {
          _handleNotificationMessageData(
            this,
            effectivePayload,
            restoreContext: true,
          );
        }
      };

      if (appearance.stage == TransferNotificationStage.completed) {
        notification.onClickAction = (index) {
          if (effectivePayload != null) {
            _handleNotificationMessageData(
              this,
              effectivePayload,
              restoreContext: true,
            );
          }
        };
      }

      if (key != null && !isTerminal) {
        _desktopNotificationsById[key] = notification;
      }

      await notification.show();

      if (appearance.stage == TransferNotificationStage.completed) {
        Timer(const Duration(seconds: 5), () async {
          try {
            await notification.close();
            notification.destroy();
          } catch (_) {}
        });
      }
    } catch (e) {
      Zap.log('Error showing desktop notification: $e');
    }
  }
}
