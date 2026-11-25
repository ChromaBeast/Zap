part of '../friend_share_workflow.dart';

extension FriendShareSenderSingleFailureSupport on FriendShareWorkflow {
  void _retrySingleSend(
    ShareableFile file,
    String friendUid,
    String transferId, {
    String? friendName,
    String label = 'Retry',
  }) {
    _setRetryActions(
      [transferId],
      label: label,
      onRetry: () => sendToFriend(
        file,
        friendUid,
        friendName: friendName,
        transferId: transferId,
      ),
    );
  }

  Future<void> _failSingleSend({
    required ShareableFile file,
    required String friendUid,
    required String transferId,
    String? friendName,
    required String status,
    required String detail,
    required String telemetryEnd,
    TransferFailureReason? failureReason,
    Map<String, Object?>? telemetryData,
    bool cancelProgress = true,
    bool scheduleCleanup = false,
    String retryLabel = 'Retry',
    String? toastTitle,
    String? toastDetail,
  }) async {
    _update(
      transferId,
      status: status,
      detail: detail,
      failureReason: failureReason,
      phase: status.toLowerCase().contains('failed')
          ? TransferUiPhase.failed
          : status.toLowerCase().contains('cancel')
              ? TransferUiPhase.cancelled
              : TransferUiPhase.preparing,
    );
    _updateFriendRecovery([transferId], status: status, detail: detail);
    if (cancelProgress) {
      await _progressService.markCancelled(transferId);
    }
    if (scheduleCleanup) {
      _scheduleCleanup(transferId);
    }
    _retrySingleSend(
      file,
      friendUid,
      transferId,
      friendName: friendName,
      label: retryLabel,
    );
    if (toastTitle != null) {
      if (toastTitle.contains('timed out') || toastTitle.contains('failed')) {
        AppToast.error(toastTitle, detail: toastDetail);
      } else {
        AppToast.info(toastTitle, detail: toastDetail);
      }
    }
    _telemetry.end(transferId, telemetryEnd, data: telemetryData ?? const {});
  }
}
