part of '../friend_share_workflow.dart';

extension FriendShareRecovery on FriendShareWorkflow {
  TransferRecoveryService get _recovery => Zap.find<TransferRecoveryService>();

  void _rememberFriendRecovery(
    List<_BatchFileDescriptor> descriptors,
    String friendUid, {
    String? friendName,
  }) {
    _recovery.upsertJob(
      TransferRecoveryJob(
        jobId: descriptors.first.transferId,
        kind: TransferRecoveryKind.friendShare,
        files: descriptors.map((item) {
          return TransferRecoveryFile.fromShareableFile(
            item.file,
            item.transferId,
          );
        }).toList(growable: false),
        updatedAt: DateTime.now(),
        status: 'Interrupted',
        detail: AppCopy.text('ui7b9999aa'),
        metadata: {
          'friendUid': friendUid,
          if (friendName != null) 'friendName': friendName,
        },
      ),
    );
  }

  void _updateFriendRecovery(
    Iterable<String> transferIds, {
    required String status,
    String? detail,
  }) {
    String? firstId;
    for (final transferId in transferIds) {
      firstId = transferId;
      break;
    }
    if (firstId == null) return;
    final job = _recovery.jobForTransferId(firstId);
    if (job == null) return;
    _recovery.updateJob(job.jobId, status: status, detail: detail);
  }

  void _clearFriendRecovery(Iterable<String> transferIds) {
    _recovery.removeTransferIds(transferIds);
  }

  void _restoreFriendRecoveryTransfers() {
    for (final job in _recovery.jobsForKind(TransferRecoveryKind.friendShare)) {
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
      final status =
          recoverable.isEmpty ? 'Source file missing' : 'Interrupted';
      final detail = recoverable.isEmpty
          ? 'The original files are no longer available.'
          : (job.detail ?? 'App closed before the transfer finished.');
      final filesToShow = recoverable.isEmpty ? job.files : recoverable;
      final friendLabel =
          job.stringMeta('friendName') ?? job.stringMeta('friendUid');
      for (final file in filesToShow) {
        if (!_transfers.containsKey(file.transferId)) {
          _addTransfer(
            file.transferId,
            file.fileName,
            isDownload: false,
            targetLabel: friendLabel,
            batchIndex: job.files.indexOf(file) + 1,
            batchCount: job.files.length,
            phase: TransferUiPhase.failed,
          );
        }
        _update(
          file.transferId,
          status: status,
          detail: detail,
          targetLabel: friendLabel,
          batchIndex: job.files.indexOf(file) + 1,
          batchCount: job.files.length,
          phase: recoverable.isEmpty
              ? TransferUiPhase.failed
              : TransferUiPhase.preparing,
        );
        _setActions(
          file.transferId,
          primaryLabel: recoverable.isEmpty
              ? AppCopy.text('ui265915f3')
              : AppCopy.text('ui8036af59'),
          primaryAction: () {
            if (recoverable.isEmpty) {
              _dismissRecoveredFriendJob(job);
              return;
            }
            unawaited(_retryRecoveredFriendJob(job.jobId));
          },
          secondaryLabel:
              recoverable.isEmpty ? null : AppCopy.text('ui265915f3'),
          secondaryAction: recoverable.isEmpty
              ? null
              : () => _dismissRecoveredFriendJob(job),
        );
      }
    }
  }

  Future<void> _retryRecoveredFriendJob(String jobId) async {
    TransferRecoveryJob? job;
    for (final item in _recovery.jobs) {
      if (item.jobId == jobId) {
        job = item;
        break;
      }
    }
    if (job == null) return;
    final friendUid = job.stringMeta('friendUid');
    final files = job.files.where((file) => file.existsSync).toList();
    if (friendUid == null || files.isEmpty) {
      _dismissRecoveredFriendJob(job);
      return;
    }
    _recovery.updateJob(job.jobId, status: 'Retrying…', detail: null);
    final shareableFiles =
        files.map((file) => file.toShareableFile()).toList(growable: false);
    final transferIds =
        files.map((file) => file.transferId).toList(growable: false);
    if (shareableFiles.length == 1) {
      await sendToFriend(
        shareableFiles.first,
        friendUid,
        friendName: job.stringMeta('friendName'),
        transferId: transferIds.first,
      );
      return;
    }
    await sendBatchToFriend(
      shareableFiles,
      friendUid,
      friendName: job.stringMeta('friendName'),
      transferIds: transferIds,
    );
  }

  void _dismissRecoveredFriendJob(TransferRecoveryJob job) {
    _clearFriendRecovery(job.files.map((file) => file.transferId));
    for (final file in job.files) {
      _dismissTransfer(file.transferId);
    }
  }
}
