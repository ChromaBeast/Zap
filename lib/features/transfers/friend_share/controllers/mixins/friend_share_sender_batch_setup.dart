part of '../friend_share_workflow.dart';

extension FriendShareSenderBatchSetup on FriendShareWorkflow {
  List<_BatchFileDescriptor> _initialiseBatchDescriptors({
    required List<ShareableFile> files,
    required List<String>? providedIds,
    required String batchId,
    required String friendUid,
    String? friendName,
  }) {
    final descriptors = <_BatchFileDescriptor>[];
    for (var i = 0; i < files.length; i += 1) {
      final file = files[i];
      final transferId = providedIds?[i] ?? _newTransferId(i);
      final targetLabel = friendName ?? friendUid;
      _cancelScheduledCleanup(transferId);
      if (!_transfers.containsKey(transferId)) {
        _addTransfer(
          transferId,
          file.name,
          isDownload: false,
          targetLabel: targetLabel,
          batchIndex: i + 1,
          batchCount: files.length,
          phase: TransferUiPhase.preparing,
        );
      }
      _setAction(transferId);
      _update(
        transferId,
        status: 'Preparing…',
        targetLabel: targetLabel,
        batchIndex: i + 1,
        batchCount: files.length,
        phase: TransferUiPhase.preparing,
      );
      _telemetry.start(transferId, type: 'friend_send', context: {
        'batchId': batchId,
        'index': i + 1,
        'count': files.length,
        'friendUid': friendUid,
        if (friendName != null) 'friendName': friendName,
        'fileName': file.name,
        'fileSize': file.size,
      });
      if (Zap.isRegistered<TransferHistoryMetadataService>()) {
        Zap.find<TransferHistoryMetadataService>().stageTransfer(
          TransferHistoryMetadata(
            historyId: transferId,
            transferId: transferId,
            batchId: batchId,
            routeType: TransferRouteType.unknown,
            encrypted: true,
            verificationState: TransferVerificationState.none,
            receiverLabel: friendName ?? friendUid,
            sourcePath: file.path,
            targetKind: TransferTargetKind.friend,
            targetUid: friendUid,
            startedAt: DateTime.now(),
            status: 'preparing',
          ),
        );
      }
      descriptors.add(_BatchFileDescriptor(
        file: file,
        transferId: transferId,
        targetLabel: targetLabel,
        batchIndex: i + 1,
        batchCount: files.length,
        phase: TransferUiPhase.preparing,
      ));
    }
    return descriptors;
  }

  void _armBatchCancelAction(
    List<_BatchFileDescriptor> descriptors,
    String friendUid,
    String requestId,
  ) {
    for (final desc in descriptors) {
      _setAction(
        desc.transferId,
        label: AppCopy.text('ui35afca3b'),
        action: () => _cancelPendingRequest(
          friendUid,
          requestId,
          descriptors.map((d) => d.transferId),
        ),
      );
      _update(
        desc.transferId,
        detail: AppCopy.text('ui3688ca7f'),
        targetLabel: desc.targetLabel,
        batchIndex: desc.batchIndex,
        batchCount: desc.batchCount,
        phase: TransferUiPhase.waiting,
      );
    }
  }

  void _retryBatch(
    List<_BatchFileDescriptor> descriptors,
    String friendUid, {
    String? friendName,
    String label = 'Retry batch',
  }) {
    final ids = descriptors.map((d) => d.transferId).toList(growable: false);
    _setRetryActions(
      ids,
      label: label,
      onRetry: () => sendBatchToFriend(
        descriptors.map((d) => d.file).toList(),
        friendUid,
        friendName: friendName,
        transferIds: ids,
      ),
    );
  }

  void _updateBatchStatus(
      List<_BatchFileDescriptor> descriptors, String status) {
    for (final desc in descriptors) {
      _update(
        desc.transferId,
        status: status,
        targetLabel: desc.targetLabel,
        batchIndex: desc.batchIndex,
        batchCount: desc.batchCount,
        phase: status.toLowerCase().contains('wait')
            ? TransferUiPhase.waiting
            : status.toLowerCase().contains('send')
                ? TransferUiPhase.transferring
                : TransferUiPhase.preparing,
      );
    }
  }
}
