part of '../remote_share_workflow.dart';

mixin _RemoteShareRecoveryMixin on _RemoteShareStateMixin {
  TransferRecoveryService get _recovery => Zap.find<TransferRecoveryService>();
  @override
  void _rememberRemoteFriendRecovery(
    ShareableFile file,
    String targetUid, {
    String? transferId,
    String? displayName,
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
        detail: AppCopy.text('ui7b9999aa'),
        metadata: {
          'targetUid': targetUid,
          if (displayName != null) 'displayName': displayName,
        },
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
        detail: AppCopy.text('ui7b9999aa'),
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
              ? AppCopy.text('uie8a961bd')
              : AppCopy.text('ui18c6da5f'),
        );
      }
      final filesToShow = recoverable.isEmpty ? job.files : recoverable;
      for (var i = 0; i < filesToShow.length; i += 1) {
        final file = filesToShow[i];
        final targetLabel = job.stringMeta('displayName') ??
            job.stringMeta('targetUid') ??
            'Device';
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
              targetLabel: targetLabel,
              batchIndex: i + 1,
              batchCount: filesToShow.length,
              phase: TransferUiPhase.failed,
            ),
          );
        } else {
          _updateTransfer(
            file.transferId,
            status: status,
            detail: detail,
            targetLabel: targetLabel,
            batchIndex: i + 1,
            batchCount: filesToShow.length,
            phase: TransferUiPhase.failed,
          );
        }
        _setTransferActions(
          file.transferId,
          primaryLabel: recoverable.isEmpty
              ? AppCopy.text('ui265915f3')
              : AppCopy.text('ui8036af59'),
          primaryAction: () {
            if (recoverable.isEmpty) {
              _dismissRecoveredRemoteJob(job);
              return;
            }
            unawaited(_retryRecoveredRemoteJob(job.jobId));
          },
          secondaryLabel:
              recoverable.isEmpty ? null : AppCopy.text('ui265915f3'),
          secondaryAction: recoverable.isEmpty
              ? null
              : () => _dismissRecoveredRemoteJob(job),
        );
      }
    }
  }
}
