part of '../friend_share_controller.dart';

extension FriendShareSenderBatch on FriendShareController {
  /// Initiate a batch transfer (single request, single accept, multiple files).
  Future<void> sendBatchToFriend(List<ShareableFile> files, String friendUid,
      {String? friendName, List<String>? transferIds}) async {
    if (files.isEmpty) return;
    final preflightOk =
        await _preflightBatchSend(files, friendUid, friendName: friendName);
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
      _updateBatchStatus(descriptors, 'Preparing transfer...');
      for (final desc in descriptors) {
        await _progressService.createProgressNode(
          transferId: desc.transferId,
          recipientUid: friendUid,
          fileName: desc.file.name,
          fileSize: desc.file.size,
        );
        _primeChecksum(desc);
        _telemetry.event(desc.transferId, 'progress_node_created');
      }
      _updateBatchStatus(descriptors, 'Calculating integrity...');
      for (final desc in descriptors) {
        await _ensureChecksum(desc);
      }

      final totalSize = descriptors.fold<int>(0, (sum, d) => sum + d.file.size);
      final summaryName = '${descriptors.length} files';

      _updateBatchStatus(descriptors, 'Creating request...');
      unawaited(
        _nudgeFriend(friendUid, summaryName).then((_) {
          for (final desc in descriptors) {
            _telemetry.event(desc.transferId, 'friend_nudged', data: {
              'friendUid': friendUid,
              'batchSize': descriptors.length,
            });
          }
        }).catchError((Object error, StackTrace stackTrace) {
          for (final desc in descriptors) {
            _telemetry.event(desc.transferId, 'friend_nudge_failed', data: {
              'friendUid': friendUid,
              'batchSize': descriptors.length,
              'error': error.toString(),
            });
          }
        }),
      );

      final requestId = await _requestService.sendRequest(
        recipientUid: friendUid,
        fileName: summaryName,
        fileSize: totalSize,
        files: descriptors
            .map((d) => TransferRequestFile(
                  fileName: d.file.name,
                  fileSize: d.file.size,
                  senderTransferId: d.transferId,
                  relativePath: d.file.normalizedRelativePath,
                  sha256: d.checksumSha256,
                ))
            .toList(),
      );
      _requestService.recordRequestSent(friendUid);

      _updateBatchStatus(descriptors, 'Waiting for acceptance...');
      _armBatchCancelAction(descriptors, friendUid, requestId);
      AppToast.loading('Waiting for acceptance...');

      final result = await _waitForAcceptance(
          friendUid, requestId, descriptors.first.transferId);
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
              ? 'Send again'
              : 'Retry batch',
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
      for (final desc in descriptors) {
        _update(desc.transferId, detail: '');
      }

      _requestService.deleteRequest(requestId, recipientUid: friendUid);

      _updateBatchStatus(acceptedDescriptors, 'Connecting...');
      final myDeviceId = _deviceService.currentDeviceId;
      if (myDeviceId == null) {
        for (final desc in acceptedDescriptors) {
          _update(desc.transferId,
              status: 'Failed (prepare)', detail: 'Device not ready');
          await _progressService.markCancelled(desc.transferId);
          _scheduleCleanup(desc.transferId);
          _telemetry.end(desc.transferId, 'no-device-id');
        }
        _retryBatch(
          acceptedDescriptors,
          friendUid,
          friendName: friendName,
        );
        return;
      }

      await _establishConnectionAndSend(
          friendUid, result.deviceId!, acceptedDescriptors,
          friendName: friendName);
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'resource-exhausted') {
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
      for (final desc in descriptors) {
        _update(desc.transferId,
            status: 'Failed (request)', detail: e.message ?? e.code);
        await _progressService.markCancelled(desc.transferId);
        _scheduleCleanup(desc.transferId);
        _telemetry.end(desc.transferId, 'failed',
            data: {'code': e.code, 'message': e.message});
      }
      _retryBatch(descriptors, friendUid, friendName: friendName);
      AppToast.error('Transfer request failed', detail: e.message ?? e.code);
    } catch (e) {
      for (final desc in descriptors) {
        _update(desc.transferId, status: 'Failed (send)', detail: e.toString());
        await _progressService.markCancelled(desc.transferId);
        _scheduleCleanup(desc.transferId);
        _telemetry
            .end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
      _retryBatch(descriptors, friendUid, friendName: friendName);
    } finally {
      _releaseTransferAdmissionFor(
        lockSeed,
        reason: 'friend_batch_finished',
      );
    }
  }
}
