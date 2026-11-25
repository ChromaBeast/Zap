part of '../friend_share_workflow.dart';

extension FriendShareQueue on FriendShareWorkflow {
  Future<void> queueSendToFriend(ShareableFile file, String friendUid,
      {String? friendName}) async {
    return queueSendBatch([file], friendUid, friendName: friendName);
  }

  Future<void> queueSendBatch(List<ShareableFile> files, String friendUid,
      {String? friendName}) async {
    if (files.isEmpty) return;
    final friendLabel = friendName ?? friendUid;

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      final descriptors = _buildDescriptors(files, friendLabel: friendLabel);
      for (final desc in descriptors) {
        if (!_transfers.containsKey(desc.transferId)) {
          _addTransfer(
            desc.transferId,
            desc.file.name,
            isDownload: false,
            targetLabel: desc.targetLabel ?? friendLabel,
            batchIndex: desc.batchIndex,
            batchCount: desc.batchCount,
            phase: desc.phase ?? TransferUiPhase.preparing,
          );
        }
      }
      _applyRateLimitToTransfers(
        descriptors.map((d) => d.transferId),
        friendUid,
        retryAfter: rateWait,
        serverTriggered: false,
      );
      return;
    }

    // Ask about an offline recipient before anything is shown as queued, so
    // a declined prompt leaves no transfer card behind.
    final offlinePrompt = _offlinePromptBeforeQueue(friendUid, friendName);
    if (offlinePrompt != null && !await offlinePrompt) return;

    final descriptors = _buildDescriptors(files, friendLabel: friendLabel);
    final completer = Completer<void>();
    _sendQueue.add(_QueuedFriendTransfer(
      descriptors: descriptors,
      friendUid: friendUid,
      friendName: friendName,
      completer: completer,
      offlineConfirmed: offlinePrompt != null,
    ));

    _markQueuedTransfers(descriptors);
    _refreshQueuePositions();

    if (_sendQueue.length > 1) {
      AppToast.info(
          AppCopy.text('ui4ef954ed', [(_sendQueue.length).toString()]));
    }

    if (!_isProcessingQueue) {
      unawaited(_processSendQueue());
    }

    return completer.future;
  }

  Future<void> _processSendQueue() async {
    _isProcessingQueue = true;
    while (_sendQueue.isNotEmpty) {
      final job = _sendQueue.removeAt(0);
      try {
        final descriptors = job.descriptors;
        if (descriptors.isEmpty) {
          job.completer.complete();
          _refreshQueuePositions();
          continue;
        }

        for (final desc in descriptors) {
          _setAction(desc.transferId);
          _update(desc.transferId, detail: '', queuePosition: 0);
        }

        if (descriptors.length == 1) {
          final desc = descriptors.first;
          await sendToFriend(desc.file, job.friendUid,
              friendName: job.friendName,
              transferId: desc.transferId,
              offlineConfirmed: job.offlineConfirmed);
        } else {
          await sendBatchToFriend(
            descriptors.map((d) => d.file).toList(),
            job.friendUid,
            friendName: job.friendName,
            transferIds: descriptors.map((d) => d.transferId).toList(),
            offlineConfirmed: job.offlineConfirmed,
          );
        }
      } catch (e) {
        Zap.log('FriendShare: queue item failed: $e');
      }
      // Preflight and admission can return before the sender updates its row.
      // A drained job must not remain displayed as pending queue work.
      for (final desc in job.descriptors) {
        if (_transfers[desc.transferId]?.status != 'Queued') continue;
        _update(
          desc.transferId,
          status: 'Failed (prepare)',
          detail: AppCopy.text('ui6fb649ee'),
          queuePosition: 0,
          phase: TransferUiPhase.failed,
        );
        _retrySingleSend(desc.file, job.friendUid, desc.transferId,
            friendName: job.friendName);
      }
      job.completer.complete();
      _refreshQueuePositions();
    }
    _isProcessingQueue = false;
  }

  void _markQueuedTransfers(List<_BatchFileDescriptor> descriptors) {
    for (final desc in descriptors) {
      if (!_transfers.containsKey(desc.transferId)) {
        _addTransfer(
          desc.transferId,
          desc.file.name,
          isDownload: false,
          targetLabel: desc.targetLabel,
          batchIndex: desc.batchIndex,
          batchCount: desc.batchCount,
          phase: desc.phase ?? TransferUiPhase.preparing,
        );
      }
      _update(
        desc.transferId,
        status: 'Queued',
        targetLabel: desc.targetLabel,
        batchIndex: desc.batchIndex,
        batchCount: desc.batchCount,
        phase: TransferUiPhase.preparing,
      );
      _setAction(
        desc.transferId,
        label: AppCopy.text('ui35afca3b'),
        action: () => _cancelQueuedTransfer(desc.transferId),
      );
    }
  }

  void _cancelQueuedTransfer(String transferId) {
    for (final job in _sendQueue) {
      final idx = job.descriptors.indexWhere((d) => d.transferId == transferId);
      if (idx == -1) continue;
      final desc = job.descriptors.removeAt(idx);
      _setAction(desc.transferId);
      _update(
        desc.transferId,
        status: 'Cancelled',
        detail: AppCopy.text('uie3cc5c0a'),
        targetLabel: desc.targetLabel,
        batchIndex: desc.batchIndex,
        batchCount: desc.batchCount,
        phase: TransferUiPhase.cancelled,
      );
      _scheduleCleanup(desc.transferId);
      _telemetry.end(desc.transferId, 'cancelled',
          data: {'reason': 'queue_cancelled'});

      if (job.descriptors.isEmpty) {
        _sendQueue.remove(job);
        job.completer.complete();
      }
      _refreshQueuePositions();
      return;
    }
  }

  void _refreshQueuePositions() {
    var position = 1;
    for (final job in _sendQueue) {
      for (final desc in job.descriptors) {
        _update(
          desc.transferId,
          queuePosition: position,
          targetLabel: desc.targetLabel,
          batchIndex: desc.batchIndex,
          batchCount: desc.batchCount,
          phase: TransferUiPhase.waiting,
        );
        position += 1;
      }
    }
  }

  List<_BatchFileDescriptor> _buildDescriptors(
    List<ShareableFile> files, {
    required String friendLabel,
  }) {
    final descriptors = <_BatchFileDescriptor>[];
    for (var i = 0; i < files.length; i += 1) {
      descriptors.add(_BatchFileDescriptor(
        file: files[i],
        transferId: _newTransferId(i),
        targetLabel: friendLabel,
        batchIndex: i + 1,
        batchCount: files.length,
        phase: TransferUiPhase.preparing,
      ));
    }
    return descriptors;
  }
}
