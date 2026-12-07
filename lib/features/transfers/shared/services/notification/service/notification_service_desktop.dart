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

    if (key != null) await _closeDesktopNotification(key);

    // Desktop toasts pop up (with sound) every time they are re-shown, and the
    // app window already shows live progress. Only requests and results earn
    // a toast; they stay in Action Center / Notification Center afterwards.
    final isRequest = appearance.stage == TransferNotificationStage.request;
    if (!isRequest &&
        (!isTerminal ||
            appearance.stage == TransferNotificationStage.cancelled ||
            appearance.stage == TransferNotificationStage.skipped)) {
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
                LocalNotificationAction(text: AppCopy.text('ui79d04770')),
              ]
            : null,
      );

      void openPayload() {
        if (effectivePayload != null) {
          _handleNotificationMessageData(
            this,
            effectivePayload,
            restoreContext: true,
          );
        }
      }

      notification.onClick = openPayload;
      if (appearance.stage == TransferNotificationStage.completed) {
        notification.onClickAction = (_) => openPayload();
      }

      if (key != null && !isTerminal) {
        _desktopNotificationsById[key] = notification;
      }

      await notification.show();
    } catch (e) {
      Zap.log('Error showing desktop notification: $e');
    }
  }

  /// Closes the toast shown earlier for [key], if one is still tracked.
  Future<void> _closeDesktopNotification(String key) async {
    final existing = _desktopNotificationsById.remove(key);
    if (existing == null) return;
    try {
      await existing.close();
      existing.destroy();
    } catch (_) {}
  }
}
