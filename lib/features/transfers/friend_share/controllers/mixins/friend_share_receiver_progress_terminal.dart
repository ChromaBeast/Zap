part of '../friend_share_workflow.dart';

void _handleFriendShareProgressStatus(
  FriendShareWorkflow controller, {
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
  required String status,
  required String stage,
}) {
  if (stage == TransferRuntimeStage.completed) {
    _friendShareProgressCompleted(
      controller,
      localTransferId: localTransferId,
      remoteTransferId: remoteTransferId,
      fileName: fileName,
    );
    return;
  }

  if (stage == TransferRuntimeStage.failed) {
    controller._update(
      localTransferId,
      status: 'Failed',
      phase: TransferUiPhase.failed,
    );
    controller._scheduleCleanup(localTransferId);
    controller._telemetry.end(localTransferId, 'failed');
    controller._releaseTransferSlotIfIdle(reason: 'friend_receive_failed');
    return;
  }

  if (status == TransferProgressStatus.done ||
      stage == TransferRuntimeStage.finalizing) {
    final receivedAll = controller._transfers[localTransferId]?.progress == 1.0;
    controller._update(
      localTransferId,
      status: receivedAll ? 'Finalizing…' : 'Receiving…',
      phase: receivedAll
          ? TransferUiPhase.verifying
          : TransferUiPhase.transferring,
    );
    return;
  }

  if (status == TransferProgressStatus.cancelled) {
    _friendShareProgressCancelled(
      controller,
      localTransferId: localTransferId,
      remoteTransferId: remoteTransferId,
      fileName: fileName,
    );
    return;
  }

  controller._update(
    localTransferId,
    status: 'Receiving…',
    phase: TransferUiPhase.transferring,
  );
}

void _friendShareProgressCompleted(
  FriendShareWorkflow controller, {
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
}) {
  controller._update(
    localTransferId,
    status: 'Completed',
    progress: 1.0,
    etaRemaining: Duration.zero,
    phase: TransferUiPhase.completed,
  );
  if (Zap.isRegistered<NotificationService>()) {
    Zap.find<NotificationService>().completeTransferNotification(
      transferId: remoteTransferId,
      fileName: fileName,
      isDownload: true,
      detail: AppCopy.text('ui9b539395'),
    );
  }
  controller._scheduleCleanup(localTransferId);
  controller._telemetry.end(localTransferId, 'completed');
  controller._releaseTransferSlotIfIdle(reason: 'friend_receive_completed');
}

void _friendShareProgressCancelled(
  FriendShareWorkflow controller, {
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
}) {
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
      detail: AppCopy.text('ui7c1c51d0'),
    );
  }
  controller._scheduleCleanup(localTransferId);
  controller._telemetry.end(localTransferId, 'cancelled');
  controller._releaseTransferSlotIfIdle(reason: 'friend_receive_cancelled');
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
        final fileName = controller._transfers[localTransferId]?.fileName ?? '';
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
          ? AppCopy.text('ui878b22e0')
          : controller._progressService.isPermissionDeniedReadError(error)
              ? AppCopy.text('uicdb373ba')
              : AppCopy.text('ui7128e835'),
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
    failureReason: error is TimeoutException
        ? TransferFailureReason.timeout
        : controller._progressService.isPermissionDeniedReadError(error)
            ? TransferFailureReason.permission
            : TransferFailureReason.other,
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
