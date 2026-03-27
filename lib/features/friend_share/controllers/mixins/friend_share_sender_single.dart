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
    if (Get.isRegistered<TransferHistoryMetadataService>()) {
      Get.find<TransferHistoryMetadataService>().stageTransfer(
        TransferHistoryMetadata(
          historyId: effectiveId,
          transferId: effectiveId,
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
        await _failSingleSend(
          file: file,
          friendUid: friendUid,
          transferId: effectiveId,
          friendName: friendName,
          status: 'Failed (prepare)',
          detail: 'Device not ready',
          telemetryEnd: 'no-device-id',
          cancelProgress: false,
        );
        return;
      }

      await _establishConnectionAndSend(
        friendUid,
        result.deviceId!,
        [descriptor],
        friendName: friendName,
      );
    } on TimeoutException {
      await _failSingleSend(
        file: file,
        friendUid: friendUid,
        transferId: effectiveId,
        friendName: friendName,
        status: 'Failed (connect)',
        detail: 'Connection timed out. Please retry.',
        telemetryEnd: 'timeout',
        scheduleCleanup: true,
        toastTitle: 'Connection timed out',
        toastDetail: 'Check your network and try again.',
      );
    } on FirebaseFunctionsException catch (e) {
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
        detail: e.message ?? e.code,
        telemetryEnd: 'failed',
        telemetryData: {'code': e.code, 'message': e.message},
        scheduleCleanup: true,
        toastTitle: 'Transfer request failed',
        toastDetail: e.message ?? e.code,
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
