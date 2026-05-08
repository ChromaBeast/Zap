part of '../friend_share_workflow.dart';

extension FriendShareSenderBatchFailure on FriendShareWorkflow {
  Future<void> _failBatchDescriptors(
    Iterable<_BatchFileDescriptor> descriptors, {
    required String status,
    required String detail,
    required String telemetryEnd,
    Map<String, Object?>? telemetryData,
    bool cancelProgress = true,
    bool scheduleCleanup = true,
  }) async {
    for (final desc in descriptors) {
      _update(desc.transferId, status: status, detail: detail);
      _updateFriendRecovery([desc.transferId], status: status, detail: detail);
      if (cancelProgress) {
        await _progressService.markCancelled(desc.transferId);
      }
      if (scheduleCleanup) {
        _scheduleCleanup(desc.transferId);
      }
      _telemetry.end(
        desc.transferId,
        telemetryEnd,
        data: telemetryData ?? const {},
      );
    }
  }
}
