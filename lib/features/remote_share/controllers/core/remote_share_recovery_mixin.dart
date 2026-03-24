part of '../remote_share_controller.dart';

mixin _RemoteShareRecoveryMixin on _RemoteShareStateMixin {
  TransferRecoveryService get _recovery => Get.find<TransferRecoveryService>();

  @override
  void _rememberRemoteFriendRecovery(
    ShareableFile file,
    String targetUid, {
    String? transferId,
  }) {
    final effectiveId =
        transferId ?? DateTime.now().millisecondsSinceEpoch.toString();
    _recovery.upsertJob(
      TransferRecoveryJob(
        jobId: effectiveId,
        kind: TransferRecoveryKind.remoteFriend,
        files: [TransferRecoveryFile.fromShareableFile(file, effectiveId)],
        updatedAt: DateTime.now(),
        status: 'Interrupted',
        detail: 'Tap Retry to continue sending.',
        metadata: {'targetUid': targetUid},
      ),
    );
  }

  @override
  void _rememberRemoteDirectRecovery({
    required List<ShareableFile> files,
    required List<String> transferIds,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
  }) {
    _recovery.upsertJob(
      TransferRecoveryJob(
        jobId: transferIds.first,
        kind: TransferRecoveryKind.remoteDirect,
        files: [
          for (var i = 0; i < files.length; i += 1)
            TransferRecoveryFile.fromShareableFile(files[i], transferIds[i]),
        ],
        updatedAt: DateTime.now(),
        status: 'Interrupted',
        detail: 'Tap Retry to continue sending.',
        metadata: {
          'targetUid': targetUid,
          'targetDeviceId': targetDeviceId,
          'displayName': displayName,
          'telemetryType': telemetryType,
          'preference': preference.name,
          if (sameLocalNetworkHint != null)
            'sameLocalNetworkHint': sameLocalNetworkHint,
        },
      ),
    );
  }

  @override
  void _updateRemoteRecovery(
    Iterable<String> transferIds, {
    required String status,
    String? detail,
  }) {
    String? firstId;
    for (final id in transferIds) {
      firstId = id;
      break;
    }
    if (firstId == null) return;
    final job = _recovery.jobForTransferId(firstId);
    if (job == null) return;
    _recovery.updateJob(job.jobId, status: status, detail: detail);
  }

  @override
  void _clearRemoteRecovery(Iterable<String> transferIds) {
    _recovery.removeTransferIds(transferIds);
  }

  void _restoreRemoteRecoveryTransfers() {
    final jobs = [
      ..._recovery.jobsForKind(TransferRecoveryKind.remoteFriend),
      ..._recovery.jobsForKind(TransferRecoveryKind.remoteDirect),
    ];
    for (final job in jobs) {
      final recoverable = job.files.where((file) => file.existsSync).toList();
      if (recoverable.length != job.files.length) {
        _recovery.updateJob(
          job.jobId,
          files: recoverable,
          detail: recoverable.isEmpty
              ? 'The original files are no longer available.'
              : 'Missing files were removed from this retry.',
        );
      }
      final filesToShow = recoverable.isEmpty ? job.files : recoverable;
      for (final file in filesToShow) {
        final existingIndex = _activeRemoteTransfers
            .indexWhere((item) => item.id == file.transferId);
        final status =
            recoverable.isEmpty ? 'Source file missing' : 'Interrupted';
        final detail = recoverable.isEmpty
            ? 'The original files are no longer available.'
            : (job.detail ?? 'App closed before the transfer finished.');
        if (existingIndex == -1) {
          _addTransfer(
            ActiveTransfer(
              id: file.transferId,
              fileName: file.fileName,
              status: status,
              progress: 0.0,
              isDownload: false,
              detail: detail,
            ),
          );
        } else {
          _updateTransfer(file.transferId, status: status, detail: detail);
        }
        _setTransferActions(
          file.transferId,
          primaryLabel: recoverable.isEmpty ? 'Dismiss' : 'Retry',
          primaryAction: () {
            if (recoverable.isEmpty) {
              _dismissRecoveredRemoteJob(job);
              return;
            }
            unawaited(_retryRecoveredRemoteJob(job.jobId));
          },
          secondaryLabel: recoverable.isEmpty ? null : 'Dismiss',
          secondaryAction: recoverable.isEmpty
              ? null
              : () => _dismissRecoveredRemoteJob(job),
        );
      }
    }
  }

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
    _recovery.updateJob(job.jobId, status: 'Retrying...', detail: null);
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
