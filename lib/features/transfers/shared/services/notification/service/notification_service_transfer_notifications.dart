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

    if (effectivePayload == null && transferId != null) {
      Zap.log(
        'showTransferNotification: no payload built for transferId=$transferId '
        '(fileName is empty). Notification will have no click-through action.',
      );
    }

    if (appearance.stage == TransferNotificationStage.cancelled ||
        appearance.stage == TransferNotificationStage.skipped) {
      if (transferId != null) {
        await cancelTransferNotification(transferId);
      }
      return;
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
      if (!_shouldDisplayNotificationPayload(effectivePayload, preferences)) {
        await cancelTransferNotification(effectivePayload.transferId);
        return;
      }
      final alertsEnabled = effectivePayload.isComplete
          ? preferences.completionAlertsEnabled
          : preferences.progressAlertsEnabled;
      if (!alertsEnabled) {
        await cancelTransferNotification(effectivePayload.transferId);
        return;
      }
    }

    final existingState =
        transferId == null ? null : _transferNotificationsById[transferId];
    final notificationId = transferId != null
        ? _notificationIdForKey(this, _transferNotificationKey(transferId))
        : DateTime.now().millisecondsSinceEpoch ~/ 1000;

    final now = DateTime.now().millisecondsSinceEpoch;
    final lastPostTime = transferId != null
        ? _lastTransferNotificationPostTimeMs[transferId]
        : null;

    final isTerminal = !ongoing ||
        appearance.stage == TransferNotificationStage.completed ||
        appearance.stage == TransferNotificationStage.failed ||
        appearance.stage == TransferNotificationStage.cancelled ||
        appearance.stage == TransferNotificationStage.skipped;

    final stageChanged = appearance.stage != existingState?.lastPostedStage;
    final isTooSoon = lastPostTime != null && (now - lastPostTime < 1000);
    final shouldThrottle = ongoing && !isTerminal && !stageChanged && isTooSoon;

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
            timestampMs:
                showCompleteIcon ? now : existingState?.timestampMs ?? now,
            animationFrame: existingState?.animationFrame ?? 0,
            lastPostedProgress: shouldThrottle
                ? existingState?.lastPostedProgress
                : safeProgress,
            lastPostedStage: shouldThrottle
                ? existingState?.lastPostedStage
                : appearance.stage,
          );

    if (shouldThrottle) {
      if (transferId != null && effectiveState != null) {
        _transferNotificationsById[transferId] = effectiveState;
        if (defaultTargetPlatform == TargetPlatform.android &&
            !kIsWeb &&
            !_activeLiveTransferIds.contains(transferId)) {
          _ensureTransferNotificationAnimation(this, transferId);
        }
      }
      return;
    }

    if (_isDesktop) {
      if (effectiveState != null) {
        if (isTerminal) {
          _transferNotificationsById.remove(transferId);
        } else {
          _transferNotificationsById[transferId!] = effectiveState;
        }
      }
      if (transferId != null) {
        if (ongoing) {
          _lastTransferNotificationPostTimeMs[transferId] = now;
        } else {
          _lastTransferNotificationPostTimeMs.remove(transferId);
        }
      }
      await _showDesktopTransferNotification(
        title: title,
        detail: detail,
        appearance: appearance,
        effectivePayload: effectivePayload,
        transferId: transferId,
        isTerminal: isTerminal,
      );
      return;
    }

    if (ongoing && indeterminate) {
      final permissionState = await ensureNotificationPermission(prompt: false);
      if (permissionState != NotificationPermissionState.notRequired &&
          permissionState != NotificationPermissionState.granted) {
        return;
      }
    }

    if (transferId != null) {
      if (ongoing) {
        _lastTransferNotificationPostTimeMs[transferId] = now;
      } else {
        _lastTransferNotificationPostTimeMs.remove(transferId);
      }
    }

    if (effectiveState != null) {
      if (!ongoing) {
        _stopTransferNotificationAnimation(this, transferId!,
            clearState: false);
        _transferNotificationsById.remove(transferId);
      } else {
        _transferNotificationsById[transferId!] = effectiveState;
      }
    }

    final canUseLiveUpdates = effectiveState != null &&
        effectivePayload is TransferActivityNotificationPayload &&
        await _upsertAndroidLiveTransferNotification(
          state: effectiveState,
          appearance: appearance,
        );
    if (canUseLiveUpdates) {
      return;
    }

    if (effectiveState != null &&
        ongoing &&
        defaultTargetPlatform == TargetPlatform.android &&
        !kIsWeb &&
        !_activeLiveTransferIds.contains(transferId)) {
      _ensureTransferNotificationAnimation(this, transferId!);
    }

    final androidDetails = await _buildAndroidTransferNotificationDetails(
      effectiveState,
      progress: safeProgress,
      ongoing: ongoing,
      indeterminate: indeterminate,
      isDownload: isDownload ?? false,
      appearance: appearance,
    );

    final DarwinNotificationDetails? darwinDetails;
    if (appearance.stage == TransferNotificationStage.request) {
      darwinDetails = const DarwinNotificationDetails(
        categoryIdentifier: NotificationService.transferRequestCategoryId,
      );
    } else if (ongoing) {
      darwinDetails = const DarwinNotificationDetails(
        categoryIdentifier: NotificationService.transferActivityCategoryId,
      );
    } else if (appearance.stage == TransferNotificationStage.completed) {
      darwinDetails = const DarwinNotificationDetails(
        categoryIdentifier: NotificationService.transferCompletedCategoryId,
      );
    } else {
      darwinDetails = null;
    }

    await _localNotifications.show(
      id: notificationId,
      title: title,
      body: appearance.progressText,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: darwinDetails,
      ),
      payload: effectivePayload?.toJsonString(),
    );

    if (appearance.stage == TransferNotificationStage.completed &&
        transferId != null &&
        defaultTargetPlatform == TargetPlatform.iOS) {
      _autoDismissTimers[transferId]?.cancel();
      _autoDismissTimers[transferId] = Timer(const Duration(seconds: 5), () {
        cancelTransferNotification(transferId);
      });
    }
  }
}
