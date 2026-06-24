part of '../friend_share_workflow.dart';

void _handleFriendShareProgressStatus(
  FriendShareWorkflow controller, {
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
  required String status,
  required String stage,
}) {
  if (stage == TransferRuntimeStage.completed ||
      stage == TransferRuntimeStage.failed) {
    return;
  }

  if (status == TransferProgressStatus.done) {
    unawaited(
        controller._runtimeWatchHandles.remove(localTransferId)?.cancel() ??
            Future<void>.value());
    controller._update(
      localTransferId,
      status: 'Finalizing...',
      progress: 0.99,
      etaRemaining: null,
      phase: TransferUiPhase.verifying,
    );
    return;
  }

  if (status == TransferProgressStatus.cancelled) {
    controller._update(
      localTransferId,
      status: 'Cancelled',
      phase: TransferUiPhase.cancelled,
    );
    if (Zap.isRegistered<NotificationService>()) {
      Zap.find<NotificationService>().cancelledTransferNotification(
        transferId: remoteTransferId,
        fileName: fileName,
        isDownload: true,
        status: 'Transfer cancelled',
        detail: 'The sender stopped the transfer.',
      );
    }
    controller._scheduleCleanup(localTransferId);
    controller._telemetry.end(localTransferId, 'cancelled');
    controller._releaseTransferSlotIfIdle(reason: 'friend_receive_cancelled');
    return;
  }

  controller._update(
    localTransferId,
    status: 'Receiving...',
    phase: TransferUiPhase.transferring,
  );
}

void _handleFriendShareProgressWatchError(
  FriendShareWorkflow controller, {
  required String localTransferId,
  required String remoteTransferId,
  required Object error,
}) {
  if (error is TimeoutException) {
    final hasActiveTransfer = controller._transfers.values.any(
      (t) =>
          t.phase == TransferUiPhase.transferring ||
          t.phase == TransferUiPhase.verifying,
    );
    if (hasActiveTransfer) {
      final senderUid = controller._transferRuntimeOwners[localTransferId];
      if (senderUid != null) {
        final fileName =
            controller._transfers[localTransferId]?.fileName ?? '';
        _watchFriendShareProgress(
          controller,
          senderUid: senderUid,
          localTransferId: localTransferId,
          remoteTransferId: remoteTransferId,
          fileName: fileName,
        );
        return;
      }
    }
  }

  if (Zap.isRegistered<NotificationService>()) {
    final fileName =
        controller._transfers[localTransferId]?.fileName ?? 'Transfer';
    Zap.find<NotificationService>().failTransferNotification(
      transferId: remoteTransferId,
      fileName: fileName,
      isDownload: true,
      status: 'Transfer unavailable',
      detail: error is TimeoutException
          ? 'Progress updates timed out while waiting for the sender.'
          : controller._progressService.isPermissionDeniedReadError(error)
              ? 'Permission denied while reading sender progress.'
              : 'Could not read sender progress.',
    );
  }
  final detail = error is TimeoutException
      ? 'Progress updates timed out while waiting for the sender.'
      : controller._progressService.isPermissionDeniedReadError(error)
          ? 'Permission denied while reading sender progress.'
          : 'Could not read sender progress.';
  controller._update(
    localTransferId,
    status: 'Transfer unavailable',
    detail: detail,
    phase: TransferUiPhase.failed,
  );
  controller._scheduleCleanup(localTransferId);
  controller._telemetry.end(localTransferId, 'failed', data: {
    'reason': 'progress_watch_failed',
    'error': error.toString(),
  });
  controller._releaseTransferSlotIfIdle(
    reason: 'friend_receive_progress_watch_failed',
  );
}

void _markFriendShareMissingSender(
  FriendShareWorkflow controller, {
  required String transferId,
}) {
  controller._update(
    transferId,
    status: 'Failed: missing sender info',
    phase: TransferUiPhase.failed,
  );
  controller._scheduleCleanup(transferId);
  controller._telemetry.end(
    transferId,
    'failed',
    data: {'reason': 'missing sender info'},
  );
  controller._releaseTransferSlotIfIdle(
      reason: 'friend_receive_missing_sender');
}
