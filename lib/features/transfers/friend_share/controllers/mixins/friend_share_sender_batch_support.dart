part of '../friend_share_workflow.dart';

extension FriendShareSenderBatchSupport on FriendShareWorkflow {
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
    _updateBatchStatus(descriptors, 'Preparing transfer...');
    for (final desc in descriptors) {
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
      _primeChecksum(desc);
      _telemetry.event(desc.transferId, 'progress_node_created');
    }

    _updateBatchStatus(descriptors, 'Calculating integrity...');
    for (final desc in descriptors) {
      await _ensureChecksum(desc);
    }
  }

  Future<String> _createBatchRequest(
    List<_BatchFileDescriptor> descriptors,
    String friendUid,
  ) async {
    final totalSize = descriptors.fold<int>(0, (sum, d) => sum + d.file.size);
    final summaryName = '${descriptors.length} files';

    _updateBatchStatus(descriptors, 'Creating request...');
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
    String? friendName,
  }) async {
    _updateBatchStatus(acceptedDescriptors, 'Connecting...');
    for (final descriptor in acceptedDescriptors) {
      await _progressService.markAccepted(descriptor.transferId);
      await _progressService.markConnecting(descriptor.transferId);
    }
    if (_deviceService.currentDeviceId == null) {
      await _failBatchDescriptors(
        acceptedDescriptors,
        status: 'Failed (prepare)',
        detail: 'Device not ready',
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
      await _establishConnectionAndSend(
        friendUid,
        deviceId,
        acceptedDescriptors,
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
        label: 'Retry connection',
      );
    }
  }
}
