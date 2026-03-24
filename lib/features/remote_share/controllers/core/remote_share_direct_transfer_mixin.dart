part of '../remote_share_controller.dart';

mixin _RemoteShareDirectTransferMixin
    on _RemoteShareStateMixin, _RemoteShareNudgeMixin {
  @override
  Future<void> _sendDirectFileToTarget({
    required ShareableFile file,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    String? transferId,
  }) async {
    await _sendDirectFilesToTargetBatch(
      this,
      files: [file],
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      transferIds: transferId == null ? null : [transferId],
    );
  }
}
