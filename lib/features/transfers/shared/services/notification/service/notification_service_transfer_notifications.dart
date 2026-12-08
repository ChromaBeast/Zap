part of '../notification_service.dart';

/// One resolved [NotificationServiceTransferNotifications.showTransferNotification]
/// call, passed between its gate and post stages.
class _TransferPost {
  const _TransferPost({
    required this.title,
    required this.body,
    required this.payload,
    required this.transferId,
    required this.isDownload,
    required this.progress,
    required this.detail,
    required this.ongoing,
    required this.indeterminate,
    required this.showCompleteIcon,
    required this.appearance,
  });

  final String title;
  final String body;
  final NotificationPayload? payload;
  final String? transferId;
  final bool? isDownload;
  final double? progress;
  final String? detail;
  final bool ongoing;
  final bool indeterminate;
  final bool showCompleteIcon;
  final _ResolvedTransferNotificationAppearance appearance;

  TransferNotificationStage get stage => appearance.stage;

  bool get isTerminal =>
      !ongoing ||
      stage == TransferNotificationStage.completed ||
      stage == TransferNotificationStage.failed ||
      stage == TransferNotificationStage.cancelled ||
      stage == TransferNotificationStage.skipped;
}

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

    if (await _suppressedByPreferences(effectivePayload)) return;

    await _postTransferNotification(_TransferPost(
      title: title,
      body: body,
      payload: effectivePayload,
      transferId: transferId,
      isDownload: isDownload,
      progress: safeProgress,
      detail: detail,
      ongoing: ongoing,
      indeterminate: indeterminate,
      showCompleteIcon: showCompleteIcon,
      appearance: appearance,
    ));
  }

  /// Clears and skips a notification the user's alert settings turn off.
  Future<bool> _suppressedByPreferences(NotificationPayload? payload) async {
    final preferences = notificationPreferences;
    if (payload is TransferRequestNotificationPayload) {
      if (!preferences.requestAlertsEnabled) {
        await _cancelNotificationKey(this, _transferRequestKey(payload));
        return true;
      }
    } else if (payload is TransferActivityNotificationPayload) {
      if (!_shouldDisplayNotificationPayload(payload, preferences)) {
        await cancelTransferNotification(payload.transferId);
        return true;
      }
      final alertsEnabled = payload.isComplete
          ? preferences.completionAlertsEnabled
          : preferences.progressAlertsEnabled;
      if (!alertsEnabled) {
        await cancelTransferNotification(payload.transferId);
        return true;
      }
    }
    return false;
  }

  Future<void> _postTransferNotification(_TransferPost post) async {
    final transferId = post.transferId;
    final existingState =
        transferId == null ? null : _transferNotificationsById[transferId];
    final now = DateTime.now().millisecondsSinceEpoch;
    final lastPostTime = transferId != null
        ? _lastTransferNotificationPostTimeMs[transferId]
        : null;

    final stageChanged = post.stage != existingState?.lastPostedStage;
    final isTooSoon = lastPostTime != null && (now - lastPostTime < 1000);
    final shouldThrottle =
        post.ongoing && !post.isTerminal && !stageChanged && isTooSoon;

    final effectiveState = transferId == null
        ? null
        : _nextTransferState(transferId, post, existingState,
            now: now, throttled: shouldThrottle);

    if (shouldThrottle) {
      if (transferId != null && effectiveState != null) {
        _transferNotificationsById[transferId] = effectiveState;
        if (!kIsWeb && !_activeLiveTransferIds.contains(transferId)) {
          _scheduleTransferProgressFlush(this, transferId);
        }
      }
      return;
    }

    if (_isDesktop) {
      await _postDesktopTransfer(post, effectiveState, now: now);
      return;
    }

    if (post.ongoing && post.indeterminate) {
      final permissionState = await ensureNotificationPermission(prompt: false);
      if (permissionState != NotificationPermissionState.notRequired &&
          permissionState != NotificationPermissionState.granted) {
        return;
      }
    }

    _recordTransferPostTime(transferId, ongoing: post.ongoing, now: now);

    if (effectiveState != null) {
      if (!post.ongoing) {
        _stopTransferNotificationAnimation(this, transferId!,
            clearState: false);
        _transferNotificationsById.remove(transferId);
      } else {
        _transferNotificationsById[transferId!] = effectiveState;
      }
    }

    final canUseLiveUpdates = effectiveState != null &&
        post.payload is TransferActivityNotificationPayload &&
        await _upsertAndroidLiveTransferNotification(
          state: effectiveState,
          appearance: post.appearance,
        );
    if (canUseLiveUpdates) {
      return;
    }

    await _showMobileTransferNotification(post, effectiveState);
  }

  /// The state to keep for [transferId]. A throttled update keeps the last
  /// posted progress and stage, so the next flush knows what changed.
  _TransferNotificationState _nextTransferState(
    String transferId,
    _TransferPost post,
    _TransferNotificationState? existingState, {
    required int now,
    required bool throttled,
  }) {
    return _TransferNotificationState(
      transferId: transferId,
      title: post.title,
      body: post.body,
      payload: post.payload,
      isDownload: post.isDownload ?? existingState?.isDownload ?? false,
      stage: post.stage,
      progress: post.progress,
      detail: post.detail,
      ongoing: post.ongoing,
      indeterminate: post.indeterminate,
      visualState: post.appearance.visualState,
      timestampMs:
          post.showCompleteIcon ? now : existingState?.timestampMs ?? now,
      lastPostedProgress:
          throttled ? existingState?.lastPostedProgress : post.progress,
      lastPostedStage: throttled ? existingState?.lastPostedStage : post.stage,
    );
  }

  void _recordTransferPostTime(
    String? transferId, {
    required bool ongoing,
    required int now,
  }) {
    if (transferId == null) return;
    if (ongoing) {
      _lastTransferNotificationPostTimeMs[transferId] = now;
    } else {
      _lastTransferNotificationPostTimeMs.remove(transferId);
    }
  }

  Future<void> _postDesktopTransfer(
    _TransferPost post,
    _TransferNotificationState? effectiveState, {
    required int now,
  }) async {
    final transferId = post.transferId;
    if (effectiveState != null) {
      if (post.isTerminal) {
        _transferNotificationsById.remove(transferId);
      } else {
        _transferNotificationsById[transferId!] = effectiveState;
      }
    }
    _recordTransferPostTime(transferId, ongoing: post.ongoing, now: now);
    await _showDesktopTransferNotification(
      title: post.title,
      detail: post.detail,
      appearance: post.appearance,
      effectivePayload: post.payload,
      transferId: transferId,
      isTerminal: post.isTerminal,
    );
  }

  Future<void> _showMobileTransferNotification(
    _TransferPost post,
    _TransferNotificationState? effectiveState,
  ) async {
    final transferId = post.transferId;
    final notificationId = transferId != null
        ? _notificationIdForKey(this, _transferNotificationKey(transferId))
        : DateTime.now().millisecondsSinceEpoch ~/ 1000;
    final androidDetails = await _buildAndroidTransferNotificationDetails(
      effectiveState,
      progress: post.progress,
      ongoing: post.ongoing,
      indeterminate: post.indeterminate,
      isDownload: post.isDownload ?? false,
      appearance: post.appearance,
    );

    await _localNotifications.show(
      id: notificationId,
      title: post.title,
      body: post.appearance.progressText,
      notificationDetails: NotificationDetails(
        android: androidDetails,
        iOS: _darwinTransferDetails(post.stage, ongoing: post.ongoing),
      ),
      payload: post.payload?.toJsonString(),
    );

    if (!post.ongoing && post.stage != TransferNotificationStage.request) {
      await _postTransferResultsSummary(this);
    }
  }
}

/// iOS replays a banner each time a notification is replaced, so progress
/// updates are passive; requests and results keep the normal alert.
DarwinNotificationDetails _darwinTransferDetails(
  TransferNotificationStage stage, {
  required bool ongoing,
}) {
  final isRequest = stage == TransferNotificationStage.request;
  return DarwinNotificationDetails(
    categoryIdentifier: isRequest
        ? NotificationService.transferRequestCategoryId
        : ongoing
            ? NotificationService.transferActivityCategoryId
            : stage == TransferNotificationStage.completed
                ? NotificationService.transferCompletedCategoryId
                : null,
    threadIdentifier:
        isRequest ? _darwinRequestsThread : _darwinTransfersThread,
    interruptionLevel: ongoing && !isRequest
        ? InterruptionLevel.passive
        : InterruptionLevel.active,
  );
}
