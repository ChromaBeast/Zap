part of '../friend_share_workflow.dart';

extension FriendShareSenderBatch on FriendShareWorkflow {
  /// Initiate a batch transfer (single request, single accept, multiple files).
  Future<void> sendBatchToFriend(List<ShareableFile> files, String friendUid,
      {String? friendName,
      List<String>? transferIds,
      bool offlineConfirmed = false}) async {
    if (files.isEmpty) return;
    final preflightOk = await _preflightBatchSend(files, friendUid,
        friendName: friendName, offlineConfirmed: offlineConfirmed);
    if (!preflightOk) return;

    final lockSeed = (transferIds != null && transferIds.isNotEmpty)
        ? transferIds.first
        : '${DateTime.now().millisecondsSinceEpoch}_batch_lock';
    final slotAcquired = _tryAcquireTransferAdmission(
      context: 'friend_batch:$lockSeed',
      kind: WebRTCTransferAdmissionKind.batch,
      transferId: lockSeed,
    );
    if (!slotAcquired) return;

    final providedIds =
        (transferIds != null && transferIds.length == files.length)
            ? transferIds
            : null;
    final batchId = DateTime.now().millisecondsSinceEpoch.toString();
    final descriptors = _initialiseBatchDescriptors(
      files: files,
      providedIds: providedIds,
      batchId: batchId,
      friendUid: friendUid,
      friendName: friendName,
    );

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      _applyRateLimitToTransfers(
        descriptors.map((d) => d.transferId),
        friendUid,
        retryAfter: rateWait,
        serverTriggered: false,
      );
      return;
    }

    try {
      await _runBatchSend(descriptors, friendUid, friendName);
    } catch (e) {
      await _handleBatchSendError(descriptors, friendUid, friendName, e);
    } finally {
      _releaseTransferAdmissionFor(
        lockSeed,
        reason: 'friend_batch_finished',
      );
    }
  }

  Future<void> _runBatchSend(
    List<_BatchFileDescriptor> descriptors,
    String friendUid,
    String? friendName,
  ) async {
    await _prepareBatchDescriptorsForSend(
      descriptors,
      friendUid,
      friendName: friendName,
    );
    final requestId = await _createBatchRequest(descriptors, friendUid);

    _updateBatchStatus(descriptors, 'Waiting for acceptance…');
    _armBatchCancelAction(descriptors, friendUid, requestId);
    AppToast.loading(AppCopy.text('ui34a5f472'));

    final result = await _waitForAcceptance(
      friendUid,
      requestId,
      descriptors.first.transferId,
      resendNotification: () => _resendNudge(
        friendUid,
        '${descriptors.length} files',
        requestId: requestId,
        fileCount: descriptors.length,
        totalSize: descriptors.fold<int>(0, (sum, d) => sum + d.file.size),
      ),
    );
    for (final desc in descriptors) {
      _setAction(desc.transferId);
    }

    if (result.decision == _AcceptanceDecision.cancelled) return;
    if (result.decision == _AcceptanceDecision.requestUnavailable) {
      await _handleRequestUnavailable(
        friendUid,
        requestId,
        descriptors.map((d) => d.transferId),
      );
      _retryBatch(descriptors, friendUid, friendName: friendName);
      return;
    }
    if (result.decision != _AcceptanceDecision.accepted ||
        result.deviceId == null) {
      await _handleRejectionOrTimeout(friendUid, requestId,
          descriptors.map((d) => d.transferId), 'no-accept');
      _retryBatch(
        descriptors,
        friendUid,
        friendName: friendName,
        label: result.decision == _AcceptanceDecision.rejected
            ? AppCopy.text('uif5910557')
            : AppCopy.text('ui8d95e2ad'),
      );
      return;
    }
    final acceptedDescriptors =
        _acceptedDescriptorsForRequest(result.request!, descriptors);
    if (acceptedDescriptors.isEmpty) {
      await _handleRejectionOrTimeout(friendUid, requestId,
          descriptors.map((d) => d.transferId), 'empty-selection');
      _retryBatch(descriptors, friendUid, friendName: friendName);
      return;
    }
    await _finishUnselectedBatchFiles(descriptors, acceptedDescriptors);
    for (final desc in acceptedDescriptors) {
      _update(desc.transferId, detail: '');
    }
    _orchestration.markRequestResolved(requestId);
    await _connectAcceptedBatch(
      acceptedDescriptors,
      friendUid,
      result.deviceId!,
      requestId: requestId,
      friendName: friendName,
    );
  }

  Future<void> _handleBatchSendError(
    List<_BatchFileDescriptor> descriptors,
    String friendUid,
    String? friendName,
    Object error,
  ) async {
    // Per-file cancellation is handled inside the shared connection sender path.
    if (error is WebRTCTransferCancelledException) return;
    if (error is ZapCallableException) {
      if (error.code == 'resource-exhausted') {
        for (final desc in descriptors) {
          await _progressService.markCancelled(desc.transferId);
        }
        _applyRateLimitToTransfers(
          descriptors.map((d) => d.transferId),
          friendUid,
          serverTriggered: true,
        );
        return;
      }
      await _failBatchDescriptors(
        descriptors,
        status: 'Failed (request)',
        detail: error.message,
        telemetryEnd: 'failed',
        telemetryData: {'code': error.code, 'message': error.message},
      );
      _retryBatch(descriptors, friendUid, friendName: friendName);
      AppToast.error(AppCopy.text('uia884d27c'), detail: error.message);
      return;
    }
    await _failBatchDescriptors(
      descriptors,
      status: 'Failed (send)',
      detail: error.toString(),
      telemetryEnd: 'failed',
      telemetryData: {'error': error.toString()},
    );
    _retryBatch(descriptors, friendUid, friendName: friendName);
  }
}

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
