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
    final descriptors = <_BatchFileDescriptor>[];
    for (var i = 0; i < files.length; i += 1) {
      final file = files[i];
      final transferId = providedIds?[i] ?? _newTransferId(i);
      if (!_transfers.containsKey(transferId)) {
        _addTransfer(transferId, file.name, isDownload: false);
      }
      _setAction(transferId);
      _update(transferId, status: 'Preparing...');
      _telemetry.start(transferId, type: 'friend_send', context: {
        'batchId': batchId,
        'index': i + 1,
        'count': files.length,
        'friendUid': friendUid,
        if (friendName != null) 'friendName': friendName,
        'fileName': file.name,
        'fileSize': file.size,
      });
      descriptors.add(_BatchFileDescriptor(file: file, transferId: transferId));
    }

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
        _update(desc.transferId, status: 'Calculating integrity...');
        await _ensureChecksum(desc);
        _telemetry.event(desc.transferId, 'progress_node_created');
      }

      final totalSize = descriptors.fold<int>(0, (sum, d) => sum + d.file.size);
      final summaryName = '${descriptors.length} files';

      _updateBatchStatus(descriptors, 'Notifying friend...');
      await _nudgeFriend(friendUid, summaryName);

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
      for (final desc in descriptors) {
        _setAction(
          desc.transferId,
          label: 'Cancel',
          action: () => _cancelPendingRequest(
            friendUid,
            requestId,
            descriptors.map((d) => d.transferId),
          ),
        );
        _update(desc.transferId, detail: 'Tap Cancel to stop');
      }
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
        return;
      }
      if (result.decision != _AcceptanceDecision.accepted ||
          result.deviceId == null) {
        await _handleRejectionOrTimeout(friendUid, requestId,
            descriptors.map((d) => d.transferId), 'no-accept');
        return;
      }
      final acceptedDescriptors =
          _acceptedDescriptorsForRequest(result.request!, descriptors);
      if (acceptedDescriptors.isEmpty) {
        await _handleRejectionOrTimeout(friendUid, requestId,
            descriptors.map((d) => d.transferId), 'empty-selection');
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
        return;
      }

      await _establishConnectionAndSend(
          friendUid, result.deviceId!, acceptedDescriptors);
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
      AppToast.error('Transfer request failed', detail: e.message ?? e.code);
    } catch (e) {
      for (final desc in descriptors) {
        _update(desc.transferId, status: 'Failed (send)', detail: e.toString());
        await _progressService.markCancelled(desc.transferId);
        _scheduleCleanup(desc.transferId);
        _telemetry
            .end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
    } finally {
      _releaseTransferAdmissionFor(
        lockSeed,
        reason: 'friend_batch_finished',
      );
    }
  }

  void _updateBatchStatus(
      List<_BatchFileDescriptor> descriptors, String status) {
    for (final desc in descriptors) {
      _update(desc.transferId, status: status);
    }
  }
}
