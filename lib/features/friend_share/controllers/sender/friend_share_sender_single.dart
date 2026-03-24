part of '../friend_share_controller.dart';

extension FriendShareSenderSingle on FriendShareController {
  Future<void> sendToFriend(ShareableFile file, String friendUid,
      {String? friendName, String? transferId}) async {
    final preflightOk =
        await _preflightSend(file, friendUid, friendName: friendName);
    if (!preflightOk) return;

    final effectiveId = transferId ?? _newTransferId();
    _cancelScheduledCleanup(effectiveId);
    final slotAcquired = _tryAcquireTransferAdmission(
      context: 'friend_send:$effectiveId',
      kind: WebRTCTransferAdmissionKind.send,
      transferId: effectiveId,
    );
    if (!slotAcquired) return;
    if (!_transfers.containsKey(effectiveId)) {
      _addTransfer(effectiveId, file.name, isDownload: false);
    }
    _setAction(effectiveId);
    _update(effectiveId, status: 'Preparing...');
    _telemetry.start(effectiveId, type: 'friend_send', context: {
      'friendUid': friendUid,
      if (friendName != null) 'friendName': friendName,
      'fileName': file.name,
      'fileSize': file.size,
    });

    final rateWait = _requestService.rateLimitRemaining(friendUid);
    if (rateWait != null) {
      _applyRateLimitToTransfers([effectiveId], friendUid,
          retryAfter: rateWait, serverTriggered: false);
      return;
    }

    try {
      final descriptor =
          _BatchFileDescriptor(file: file, transferId: effectiveId);
      _update(effectiveId, status: 'Preparing transfer...');
      final progressFuture = _progressService.createProgressNode(
        transferId: effectiveId,
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
      );
      _primeChecksum(descriptor);
      await progressFuture;
      _telemetry.event(effectiveId, 'progress_node_created');
      _update(effectiveId, status: 'Calculating integrity...');
      await _ensureChecksum(descriptor);

      _update(effectiveId, status: 'Creating request...');
      unawaited(
        _nudgeFriend(friendUid, file.name).then((_) {
          _telemetry.event(effectiveId, 'friend_nudged', data: {
            'friendUid': friendUid,
          });
        }).catchError((Object error, StackTrace stackTrace) {
          _telemetry.event(effectiveId, 'friend_nudge_failed', data: {
            'friendUid': friendUid,
            'error': error.toString(),
          });
        }),
      );
      final requestId = await _requestService.sendRequest(
        recipientUid: friendUid,
        fileName: file.name,
        fileSize: file.size,
        files: [
          TransferRequestFile(
            fileName: file.name,
            fileSize: file.size,
            senderTransferId: effectiveId,
            relativePath: file.normalizedRelativePath,
            sha256: descriptor.checksumSha256,
          ),
        ],
      );
      _requestService.recordRequestSent(friendUid);
      _telemetry
          .event(effectiveId, 'request_sent', data: {'requestId': requestId});

      _update(effectiveId, status: 'Waiting for acceptance...');
      _setAction(
        effectiveId,
        label: 'Cancel',
        action: () =>
            _cancelPendingRequest(friendUid, requestId, [effectiveId]),
      );
      _update(effectiveId, detail: 'Tap Cancel to stop');
      AppToast.loading('Waiting for acceptance...');

      final result =
          await _waitForAcceptance(friendUid, requestId, effectiveId);
      _setAction(effectiveId);

      if (result.decision == _AcceptanceDecision.cancelled) return;
      if (result.decision == _AcceptanceDecision.requestUnavailable) {
        await _handleRequestUnavailable(friendUid, requestId, [effectiveId]);
        _setRetryActions(
          [effectiveId],
          onRetry: () => sendToFriend(
            file,
            friendUid,
            friendName: friendName,
            transferId: effectiveId,
          ),
        );
        return;
      }
      if (result.decision != _AcceptanceDecision.accepted ||
          result.deviceId == null) {
        await _handleRejectionOrTimeout(
            friendUid, requestId, [effectiveId], 'no-accept');
        _setRetryActions(
          [effectiveId],
          onRetry: () => sendToFriend(
            file,
            friendUid,
            friendName: friendName,
            transferId: effectiveId,
          ),
          label: result.decision == _AcceptanceDecision.rejected
              ? 'Send again'
              : 'Retry',
        );
        return;
      }
      _update(effectiveId, detail: '');

      _requestService.deleteRequest(requestId, recipientUid: friendUid);

      _update(effectiveId, status: 'Connecting...');
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        _update(effectiveId,
            status: 'Failed (prepare)', detail: 'Device not ready');
        _setRetryActions(
          [effectiveId],
          onRetry: () => sendToFriend(
            file,
            friendUid,
            friendName: friendName,
            transferId: effectiveId,
          ),
        );
        _telemetry.end(effectiveId, 'no-device-id');
        return;
      }

      await _establishConnectionAndSend(
        friendUid,
        result.deviceId!,
        [descriptor],
        friendName: friendName,
      );
    } on TimeoutException {
      _update(effectiveId,
          status: 'Failed (connect)',
          detail: 'Connection timed out. Please retry.');
      await _progressService.markCancelled(effectiveId);
      _scheduleCleanup(effectiveId);
      _setRetryActions(
        [effectiveId],
        onRetry: () => sendToFriend(
          file,
          friendUid,
          friendName: friendName,
          transferId: effectiveId,
        ),
      );
      AppToast.error('Connection timed out',
          detail: 'Check your network and try again.');
      _telemetry.end(effectiveId, 'timeout');
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
        await _progressService.markCancelled(effectiveId);
        _applyRateLimitToTransfers([effectiveId], friendUid,
            serverTriggered: true);
        return;
      }
      _update(effectiveId,
          status: 'Failed (request)', detail: e.message ?? e.code);
      await _progressService.markCancelled(effectiveId);
      _scheduleCleanup(effectiveId);
      _setRetryActions(
        [effectiveId],
        onRetry: () => sendToFriend(
          file,
          friendUid,
          friendName: friendName,
          transferId: effectiveId,
        ),
      );
      AppToast.error('Transfer request failed', detail: e.message ?? e.code);
      _telemetry.end(effectiveId, 'failed',
          data: {'code': e.code, 'message': e.message});
    } catch (e) {
      _update(effectiveId,
          status: 'Failed (send)', detail: e.toString().split('\n').first);
      await _progressService.markCancelled(effectiveId);
      _setRetryActions(
        [effectiveId],
        onRetry: () => sendToFriend(
          file,
          friendUid,
          friendName: friendName,
          transferId: effectiveId,
        ),
      );
      _telemetry.end(effectiveId, 'failed', data: {'error': e.toString()});
    } finally {
      _releaseTransferAdmissionFor(
        effectiveId,
        reason: 'friend_send_finished',
      );
    }
  }
}
