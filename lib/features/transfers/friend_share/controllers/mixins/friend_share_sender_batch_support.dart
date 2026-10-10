part of '../friend_share_workflow.dart';

extension FriendShareSenderBatchSupport on FriendShareWorkflow {
  Future<void> _finishUnselectedBatchFiles(
    List<_BatchFileDescriptor> descriptors,
    List<_BatchFileDescriptor> acceptedDescriptors,
  ) async {
    final acceptedIds = acceptedDescriptors.map((d) => d.transferId).toSet();
    for (final descriptor in descriptors) {
      final id = descriptor.transferId;
      if (acceptedIds.contains(id)) continue;
      _update(
        id,
        status: 'Not selected',
        detail: 'The recipient did not select this file.',
        phase: TransferUiPhase.cancelled,
      );
      _setAction(id);
      await _progressService.markCancelled(id, actor: 'receiver');
      _clearFriendRecovery([id]);
      _scheduleCleanup(id);
      _telemetry.end(id, 'not-selected');
    }
  }

  Future<void> _prepareBatchDescriptorsForSend(
    List<_BatchFileDescriptor> descriptors,
    String friendUid, {
    String? friendName,
  }) async {
    _rememberFriendRecovery(
      descriptors,
      friendUid,
      friendName: friendName,
    );
    _updateBatchStatus(descriptors, 'Preparing transfer…');
    // Prime all checksums immediately in parallel background isolates so they
    // can race against the network round-trips ahead.
    for (final desc in descriptors) {
      _primeChecksum(desc);
    }
    // Create progress nodes and register runtime watchers in parallel.
    await Future.wait(descriptors.map((desc) async {
      await _progressService.createProgressNode(
        transferId: desc.transferId,
        recipientUid: friendUid,
        fileName: desc.file.name,
        fileSize: desc.file.size,
      );
      _watchTransferRuntime(
        transferId: desc.transferId,
        senderUid: _authService.currentUser?.uid ?? '',
      );
      _telemetry.event(desc.transferId, 'progress_node_created');
    }));
  }

  Future<String> _createBatchRequest(
    List<_BatchFileDescriptor> descriptors,
    String friendUid,
  ) async {
    final totalSize = descriptors.fold<int>(0, (sum, d) => sum + d.file.size);
    final summaryName = '${descriptors.length} files';

    _updateBatchStatus(descriptors, 'Creating request…');
    final dispatch = await _orchestration.ensureFriendRequest(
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
      sendNudge: (requestId) async {
        await _nudgeFriend(
          friendUid,
          summaryName,
          requestId: requestId,
          fileCount: descriptors.length,
          totalSize: totalSize,
        );
        for (final desc in descriptors) {
          _telemetry.event(desc.transferId, 'friend_nudged', data: {
            'friendUid': friendUid,
            'batchSize': descriptors.length,
            'requestId': requestId,
          });
        }
      },
    );
    return dispatch.requestId;
  }

  Future<void> _connectAcceptedBatch(
    List<_BatchFileDescriptor> acceptedDescriptors,
    String friendUid,
    String deviceId, {
    required String requestId,
    String? friendName,
  }) async {
    _updateBatchStatus(acceptedDescriptors, 'Connecting…');
    for (final descriptor in acceptedDescriptors) {
      unawaited(_progressService.markAccepted(descriptor.transferId));
      unawaited(_progressService.markConnecting(descriptor.transferId));
    }
    if (_deviceService.currentDeviceId == null) {
      await _failBatchDescriptors(
        acceptedDescriptors,
        status: 'Failed (prepare)',
        detail: AppCopy.text('uifc966021'),
        telemetryEnd: 'no-device-id',
      );
      _retryBatch(
        acceptedDescriptors,
        friendUid,
        friendName: friendName,
      );
      return;
    }

    try {
      // Checksums were primed before the request was sent. Await them here —
      // after the friend accepted — so the isolates had maximum time to finish.
      await Future.wait(acceptedDescriptors.map(_ensureChecksum));
      await _establishConnectionAndSend(
        friendUid,
        deviceId,
        acceptedDescriptors,
        requestId: requestId,
        friendName: friendName,
      );
    } catch (e) {
      await _failBatchDescriptors(
        acceptedDescriptors,
        status: 'Failed (connection)',
        detail: e.toString(),
        telemetryEnd: 'connection_failed',
        telemetryData: {'error': e.toString()},
      );
      _retryBatch(
        acceptedDescriptors,
        friendUid,
        friendName: friendName,
        label: AppCopy.text('ui6437cb8b'),
      );
    }
  }
}
