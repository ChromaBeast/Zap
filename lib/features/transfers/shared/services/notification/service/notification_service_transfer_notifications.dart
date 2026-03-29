part of '../notification_service.dart';

extension NotificationServiceTransferNotifications on NotificationService {
  Future<void> showTransferNotification({
    required String title,
    required String body,
    NotificationPayload? payload,
    String? transferId,
    String? fileName,
    bool? isDownload,
    double? progress,
    bool ongoing = false,
    bool indeterminate = false,
    bool showCompleteIcon = false,
  }) async {
    if (kIsWeb) return;

    final effectivePayload = payload ??
        _buildTransferActivityPayload(
          transferId: transferId,
          fileName: fileName,
          isDownload: isDownload,
          progress: progress,
          ongoing: ongoing,
          showCompleteIcon: showCompleteIcon,
        );
    final preferences = notificationPreferences;
    final notificationBody =
        showCompleteIcon ? body : progress == null ? body : _progressBody(body, progress);

    if (fileName != null && fileName.isNotEmpty) {
      await _cancelPendingRequestNotificationsForFile(this, fileName);
    }

    if (effectivePayload is TransferRequestNotificationPayload) {
      if (!preferences.requestAlertsEnabled) {
        await _cancelNotificationKey(
          this,
          _transferRequestKey(effectivePayload),
        );
        return;
      }
    } else if (effectivePayload is TransferActivityNotificationPayload) {
      final alertsEnabled = effectivePayload.isComplete
          ? preferences.completionAlertsEnabled
          : preferences.progressAlertsEnabled;
      if (!alertsEnabled) {
        await cancelTransferNotification(effectivePayload.transferId);
        return;
      }
    }

    if (defaultTargetPlatform == TargetPlatform.windows ||
        defaultTargetPlatform == TargetPlatform.linux ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      try {
        final notification = LocalNotification(
          title: title,
          body: notificationBody,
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
        await notification.show();
      } catch (e) {
        Get.log('Error showing desktop notification: $e');
      }
      return;
    }

    if (ongoing && indeterminate) {
      final permissionState = await ensureNotificationPermission();
      if (permissionState != NotificationPermissionState.notRequired &&
          permissionState != NotificationPermissionState.granted) {
        AppToast.info(
          'Enable notifications in Settings to receive transfer alerts.',
        );
        return;
      }
    }

    final safeProgress = progress?.clamp(0.0, 1.0);
    final existingState =
        transferId == null ? null : _transferNotificationsById[transferId];
    final notificationId = transferId != null
        ? _notificationIdForKey(this, _transferNotificationKey(transferId))
        : DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final effectiveState = transferId == null
        ? null
        : _TransferNotificationState(
            transferId: transferId,
            title: title,
            body: body,
            payload: effectivePayload,
            isDownload: isDownload ?? existingState?.isDownload ?? false,
            progress: safeProgress,
            ongoing: ongoing,
            indeterminate: indeterminate,
            visualState: showCompleteIcon
                ? _TransferNotificationVisualState.complete
                : _TransferNotificationVisualState.inProgress,
            timestampMs: showCompleteIcon
                ? DateTime.now().millisecondsSinceEpoch
                : existingState?.timestampMs ??
                    DateTime.now().millisecondsSinceEpoch,
            animationFrame: existingState?.animationFrame ?? 0,
          );

    if (effectiveState != null) {
      if (ongoing &&
          defaultTargetPlatform == TargetPlatform.android &&
          !kIsWeb) {
        _transferNotificationsById[transferId!] = effectiveState;
        _ensureTransferNotificationAnimation(this, transferId);
      } else {
        _stopTransferNotificationAnimation(this, transferId!,
            clearState: false);
        _transferNotificationsById.remove(transferId);
      }
    }

    final androidDetails = await _buildAndroidTransferNotificationDetails(
      effectiveState,
      progress: safeProgress,
      ongoing: ongoing,
      indeterminate: indeterminate,
      isDownload: isDownload ?? false,
      fallbackVisualState: showCompleteIcon
          ? _TransferNotificationVisualState.complete
          : _TransferNotificationVisualState.inProgress,
    );

    await _localNotifications.show(
      id: notificationId,
      title: title,
      body: showCompleteIcon
          ? body
          : safeProgress == null
              ? body
              : _progressBody(body, safeProgress),
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: effectivePayload?.toJsonString(),
    );
  }

  Future<void> showTransferStartedNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
  }) {
    return showTransferNotification(
      title: fileName,
      body: isDownload ? 'Receiving transfer' : 'Sending transfer',
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      ongoing: true,
      indeterminate: true,
    );
  }

  Future<void> updateTransferProgressNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required double progress,
    String? status,
  }) {
    final direction = isDownload ? 'Receiving transfer' : 'Sending transfer';
    return showTransferNotification(
      title: fileName,
      body: status?.isNotEmpty == true ? status! : direction,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: progress,
      ongoing: progress < 1.0,
    );
  }

  Future<void> completeTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
  }) {
    return showTransferNotification(
      title: fileName,
      body: isDownload ? 'Transfer complete' : 'Sent successfully',
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: 1.0,
      ongoing: false,
      showCompleteIcon: true,
    );
  }

  Future<void> cancelTransferNotification(String transferId) async {
    _stopTransferNotificationAnimation(this, transferId);
    await _cancelNotificationKey(this, _transferNotificationKey(transferId));
  }
}
