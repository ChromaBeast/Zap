part of '../remote_share_controller.dart';

void _dismissRemoteTransfer(
    _RemoteShareStateMixin controller, String transferId) {
  controller._transferCleanupTimers.remove(transferId)?.cancel();
  controller._transferSessionIds.remove(transferId);
  controller._activeRemoteTransfers
      .removeWhere((transfer) => transfer.id == transferId);
}

void _scheduleDirectTransferRetry(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchEntry entry, {
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  required bool? sameLocalNetworkHint,
}) {
  controller._setTransferActions(
    entry.transferId,
    primaryLabel: 'Retry',
    primaryAction: () {
      controller._setTransferActions(entry.transferId);
      unawaited(controller._sendDirectFileToTarget(
        file: entry.file,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        displayName: displayName,
        telemetryType: telemetryType,
        preference: preference,
        sameLocalNetworkHint: sameLocalNetworkHint,
        transferId: entry.transferId,
      ));
    },
    secondaryLabel: 'Dismiss',
    secondaryAction: () {
      controller._clearRemoteRecovery([entry.transferId]);
      _dismissRemoteTransfer(controller, entry.transferId);
    },
  );
}
