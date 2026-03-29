part of '../friend_share_controller.dart';

void _handleFriendShareProgressStatus(
  FriendShareController controller, {
  required String requestId,
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
  required String status,
}) {
  if (status == 'done') {
    controller._update(
      localTransferId,
      status: 'Completed',
      progress: 1.0,
      etaRemaining: Duration.zero,
      phase: TransferUiPhase.completed,
    );
    if (Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>().completeTransferNotification(
        transferId: remoteTransferId,
        fileName: fileName,
        isDownload: true,
      );
    }
    controller._progressService.cancelWatch(remoteTransferId);
    controller._scheduleCleanup(localTransferId);
    controller._telemetry.end(localTransferId, 'completed');
    controller._releaseTransferAdmissionFor(
      requestId,
      reason: 'friend_receive_done',
    );
    return;
  }

  if (status == 'cancelled') {
    controller._update(
      localTransferId,
      status: 'Cancelled',
      phase: TransferUiPhase.cancelled,
    );
    if (Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>()
          .cancelTransferNotification(remoteTransferId);
    }
    controller._progressService.cancelWatch(remoteTransferId);
    controller._scheduleCleanup(localTransferId);
    controller._telemetry.end(localTransferId, 'cancelled');
    controller._releaseTransferAdmissionFor(
      requestId,
      reason: 'friend_receive_cancelled',
    );
    return;
  }

  controller._update(
    localTransferId,
    status: 'Receiving...',
    phase: TransferUiPhase.transferring,
  );
}

void _handleFriendShareProgressWatchError(
  FriendShareController controller, {
  required String requestId,
  required String localTransferId,
  required String remoteTransferId,
  required Object error,
}) {
  if (Get.isRegistered<NotificationService>()) {
    Get.find<NotificationService>().cancelTransferNotification(
      remoteTransferId,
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
  controller._releaseTransferAdmissionFor(
    requestId,
    reason: 'friend_receive_progress_watch_failed',
  );
}

void _markFriendShareMissingSender(
  FriendShareController controller, {
  required String requestId,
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
  controller._releaseTransferAdmissionFor(
    requestId,
    reason: 'friend_receive_missing_sender',
  );
}
