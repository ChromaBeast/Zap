part of '../remote_share_workflow.dart';

void _failDirectTransferEntries(
  _RemoteShareStateMixin controller,
  Iterable<_DirectTransferBatchEntry> entries, {
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  required bool? sameLocalNetworkHint,
  required String status,
  required String detail,
  TransferFailureReason? failureReason,
  required String telemetryEnd,
}) {
  for (final entry in entries) {
    controller._updateTransfer(entry.transferId,
        status: status, detail: detail, failureReason: failureReason);
    controller._updateRemoteRecovery([entry.transferId],
        status: status, detail: detail);
    _scheduleDirectTransferRetry(
      controller,
      entry,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
    );
    controller._telemetry
        .end(entry.transferId, telemetryEnd, data: {'error': detail});
  }
}
