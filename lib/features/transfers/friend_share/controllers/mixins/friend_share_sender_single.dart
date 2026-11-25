part of '../friend_share_workflow.dart';

extension FriendShareSenderSingle on FriendShareWorkflow {
  Future<void> sendToFriend(ShareableFile file, String friendUid,
      {String? friendName,
      String? transferId,
      bool offlineConfirmed = false}) async {
    final preflightOk = await _preflightSend(file, friendUid,
        friendName: friendName, offlineConfirmed: offlineConfirmed);
    if (!preflightOk) return;

    final effectiveId = transferId ?? _newTransferId();
    _cancelScheduledCleanup(effectiveId);
    final slotAcquired = _tryAcquireTransferAdmission(
      context: 'friend_send:$effectiveId',
      kind: WebRTCTransferAdmissionKind.send,
      transferId: effectiveId,
    );
    if (!slotAcquired) return;
    _prepareSingleSendTransfer(
      file: file,
      friendUid: friendUid,
      transferId: effectiveId,
      friendName: friendName,
    );

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      _applyRateLimitToTransfers([effectiveId], friendUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      final descriptor =
          _BatchFileDescriptor(file: file, transferId: effectiveId);
      _rememberFriendRecovery(
        [descriptor],
        friendUid,
        friendName: friendName,
      );
      _update(effectiveId, status: 'Preparing transfer…');
      // Start the SHA-256 checksum in the background immediately. It will be
      // awaited in _connectAcceptedSingle, just before sendData, by which point
      // the ICE negotiation has typically consumed enough time for it to finish.
      _primeChecksum(descriptor);
      await _progressService.createProgressNode(
        transferId: effectiveId,
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
      );
      _telemetry.event(effectiveId, 'progress_node_created');
      final requestId = await _createSingleRequest(
        file: file,
        descriptor: descriptor,
        friendUid: friendUid,
        transferId: effectiveId,
        friendName: friendName,
      );

      _update(effectiveId, status: 'Waiting for acceptance…');
      _setAction(
        effectiveId,
        label: AppCopy.text('ui35afca3b'),
        action: () =>
            _cancelPendingRequest(friendUid, requestId, [effectiveId]),
      );
      _update(effectiveId, detail: AppCopy.text('ui3688ca7f'));
      AppToast.loading(AppCopy.text('ui34a5f472'));

      final result = await _waitForAcceptance(
        friendUid,
        requestId,
        effectiveId,
        resendNotification: () => _resendNudge(
          friendUid,
          file.name,
          requestId: requestId,
          totalSize: file.size,
        ),
      );
      _setAction(effectiveId);

      if (result.decision == _AcceptanceDecision.cancelled) return;
      if (result.decision == _AcceptanceDecision.requestUnavailable) {
        await _handleRequestUnavailable(friendUid, requestId, [effectiveId]);
        _retrySingleSend(
          file,
          friendUid,
          effectiveId,
          friendName: friendName,
        );
        return;
      }
      if (result.decision != _AcceptanceDecision.accepted ||
          result.deviceId == null) {
        await _handleRejectionOrTimeout(
            friendUid, requestId, [effectiveId], 'no-accept');
        _retrySingleSend(
          file,
          friendUid,
          effectiveId,
          friendName: friendName,
          label: result.decision == _AcceptanceDecision.rejected
              ? AppCopy.text('uif5910557')
              : AppCopy.text('ui8036af59'),
        );
        return;
      }
      _update(effectiveId, detail: '');
      _orchestration.markRequestResolved(requestId);
      await _connectAcceptedSingle(
        file: file,
        descriptor: descriptor,
        friendUid: friendUid,
        deviceId: result.deviceId!,
        transferId: effectiveId,
        requestId: requestId,
        friendName: friendName,
      );
    } on WebRTCTransferCancelledException catch (e) {
      _handleTransferFinalized(e.finalization);
    } on TimeoutException {
      await _failSingleSend(
        file: file,
        friendUid: friendUid,
        transferId: effectiveId,
        friendName: friendName,
        status: 'Failed (connect)',
        detail: AppCopy.text('uif93b3e8e'),
        failureReason: TransferFailureReason.timeout,
        telemetryEnd: 'timeout',
        scheduleCleanup: true,
        toastTitle: 'Connection timed out',
        toastDetail: 'Check your network and try again.',
      );
    } on ZapCallableException catch (e) {
      if (e.code == 'resource-exhausted') {
        await _progressService.markCancelled(effectiveId);
        _applyRateLimitToTransfers([effectiveId], friendUid,
            serverTriggered: true);
        return;
      }
      await _failSingleSend(
        file: file,
        friendUid: friendUid,
        transferId: effectiveId,
        friendName: friendName,
        status: 'Failed (request)',
        detail: e.message,
        telemetryEnd: 'failed',
        telemetryData: {'code': e.code, 'message': e.message},
        scheduleCleanup: true,
        toastTitle: 'Transfer request failed',
        toastDetail: e.message,
      );
    } catch (e) {
      await _failSingleSend(
        file: file,
        friendUid: friendUid,
        transferId: effectiveId,
        friendName: friendName,
        status: 'Failed (send)',
        detail: e.toString().split('\n').first,
        telemetryEnd: 'failed',
        telemetryData: {'error': e.toString()},
      );
    } finally {
      _releaseTransferAdmissionFor(
        effectiveId,
        reason: 'friend_send_finished',
      );
    }
  }
}
