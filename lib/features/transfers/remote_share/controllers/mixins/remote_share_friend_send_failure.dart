part of '../remote_share_workflow.dart';

mixin _RemoteShareFriendSendFailureMixin
    on _RemoteShareStateMixin, _RemoteShareFriendSendActionsMixin {
  void _failRemoteFriendTransfer({
    required ShareableFile file,
    required String targetUid,
    required String transferId,
    required String status,
    required String detail,
    required String telemetryEnd,
    String retryLabel = 'Retry',
    Map<String, Object?>? telemetryData,
    String? toastTitle,
    String? toastDetail,
    bool infoToast = false,
  }) {
    _updateTransfer(transferId,
        status: status, detail: detail, phase: TransferUiPhase.failed);
    _updateRemoteRecovery([transferId], status: status, detail: detail);
    _scheduleRemoteFriendRetry(
      file: file,
      targetUid: targetUid,
      transferId: transferId,
      label: retryLabel,
    );
    if (toastTitle != null) {
      infoToast
          ? AppToast.info(toastTitle, detail: toastDetail)
          : AppToast.error(toastTitle, detail: toastDetail);
    }
    _telemetry.end(transferId, telemetryEnd, data: telemetryData ?? const {});
  }
}
