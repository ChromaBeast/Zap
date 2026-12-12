part of '../remote_share_workflow.dart';

extension _RemoteShareRecoveryRetry on _RemoteShareRecoveryMixin {
  Future<void> _retryRecoveredRemoteJob(String jobId) async {
    TransferRecoveryJob? job;
    for (final item in _recovery.jobs) {
      if (item.jobId == jobId) {
        job = item;
        break;
      }
    }
    if (job == null) return;
    final files = job.files.where((file) => file.existsSync).toList();
    if (files.isEmpty) {
      _dismissRecoveredRemoteJob(job);
      return;
    }
    _recovery.updateJob(job.jobId, status: 'Retrying…', detail: null);
    if (job.kind == TransferRecoveryKind.remoteFriend) {
      final targetUid = job.stringMeta('targetUid');
      if (targetUid == null) {
        _dismissRecoveredRemoteJob(job);
        return;
      }
      await initiateUserTransfer(
        files.first.toShareableFile(),
        targetUid,
        transferId: files.first.transferId,
      );
      return;
    }
    final preferenceName = job.stringMeta('preference');
    final preference = DirectTransferPreference.values.firstWhere(
      (item) => item.name == preferenceName,
      orElse: () => DirectTransferPreference.auto,
    );
    await _sendDirectFilesToTargetBatch(
      this,
      files:
          files.map((file) => file.toShareableFile()).toList(growable: false),
      targetUid: job.stringMeta('targetUid') ?? '',
      targetDeviceId: job.stringMeta('targetDeviceId') ?? '',
      displayName: job.stringMeta('displayName') ?? 'Device',
      telemetryType: job.stringMeta('telemetryType') ?? 'remote_device_send',
      preference: preference,
      sameLocalNetworkHint: job.boolMeta('sameLocalNetworkHint'),
      transferIds: files.map((file) => file.transferId).toList(growable: false),
    );
  }

  void _dismissRecoveredRemoteJob(TransferRecoveryJob job) {
    _clearRemoteRecovery(job.files.map((file) => file.transferId));
    for (final file in job.files) {
      _dismissRemoteTransfer(this, file.transferId);
    }
  }
}
