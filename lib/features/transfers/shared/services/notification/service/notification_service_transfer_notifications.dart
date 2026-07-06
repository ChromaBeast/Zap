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
    String? detail,
    TransferNotificationStage? stage,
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
    final safeProgress = progress?.clamp(0.0, 1.0);
    final appearance = _resolveTransferNotificationAppearance(
      body: body,
      detail: detail,
      isDownload: isDownload ?? false,
      ongoing: ongoing,
      indeterminate: indeterminate,
      showCompleteIcon: showCompleteIcon,
      progress: safeProgress,
      stage: stage,
    );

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
          body: detail == null || detail.trim().isEmpty
              ? appearance.progressText
              : '${appearance.progressText}\n${detail.trim()}',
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
        Zap.log('Error showing desktop notification: $e');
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
            stage: appearance.stage,
            progress: safeProgress,
            detail: detail,
            ongoing: ongoing,
            indeterminate: indeterminate,
            visualState: appearance.visualState,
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

    final canUseLiveUpdates = effectiveState != null &&
        effectivePayload is TransferActivityNotificationPayload &&
        await _upsertAndroidLiveTransferNotification(
          state: effectiveState,
          appearance: appearance,
        );
    if (canUseLiveUpdates) {
      if (transferId != null) {
        _stopTransferNotificationAnimation(this, transferId, clearState: false);
      }
      return;
    }

    final androidDetails = await _buildAndroidTransferNotificationDetails(
      effectiveState,
      progress: safeProgress,
      ongoing: ongoing,
      indeterminate: indeterminate,
      isDownload: isDownload ?? false,
      appearance: appearance,
    );

    await _localNotifications.show(
      id: notificationId,
      title: title,
      body: appearance.progressText,
      notificationDetails: NotificationDetails(android: androidDetails),
      payload: effectivePayload?.toJsonString(),
    );
  }

  Future<void> showTransferStartedNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String? status,
    String? detail,
    TransferNotificationStage? stage,
  }) async {
    // Cancel any pending file-request notification for this filename once,
    // when the transfer actually starts (not on every progress event).
    if (fileName.isNotEmpty) {
      await _cancelPendingRequestNotificationsForFile(this, fileName);
    }
    return showTransferNotification(
      title: fileName,
      body: status ??
          (isDownload ? 'Preparing to receive' : 'Preparing transfer'),
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: stage ?? TransferNotificationStage.preparing,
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
    String? detail,
    TransferNotificationStage? stage,
  }) {
    final direction = isDownload ? 'Receiving transfer' : 'Sending transfer';
    return showTransferNotification(
      title: fileName,
      body: status?.isNotEmpty == true ? status! : direction,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: progress,
      detail: detail,
      stage: stage,
      ongoing: progress < 1.0,
    );
  }

  Future<void> completeTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String? status,
    String? detail,
  }) {
    return showTransferNotification(
      title: fileName,
      body: status ??
          (isDownload ? 'Saved on this device' : 'Saved on recipient device'),
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.completed,
      progress: 1.0,
      ongoing: false,
      showCompleteIcon: true,
    );
  }

  Future<void> failTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String status,
    String? detail,
  }) {
    return showTransferNotification(
      title: fileName,
      body: status,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.failed,
      ongoing: false,
    );
  }

  Future<void> skipTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String status = 'Skipped existing file',
    String? detail,
  }) {
    return showTransferNotification(
      title: fileName,
      body: status,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.skipped,
      ongoing: false,
    );
  }

  Future<void> cancelledTransferNotification({
    required String transferId,
    required String fileName,
    required bool isDownload,
    String status = 'Transfer cancelled',
    String? detail,
  }) {
    return showTransferNotification(
      title: fileName,
      body: status,
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      detail: detail,
      stage: TransferNotificationStage.cancelled,
      ongoing: false,
    );
  }

  Future<void> cancelTransferNotification(String transferId) async {
    _stopTransferNotificationAnimation(this, transferId);
    await _cancelAndroidLiveTransferNotification(transferId);
    await _cancelNotificationKey(this, _transferNotificationKey(transferId));
  }
}
