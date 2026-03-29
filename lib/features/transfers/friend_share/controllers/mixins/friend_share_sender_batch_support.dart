part of '../friend_share_controller.dart';

extension FriendShareSenderBatchSupport on FriendShareController {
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
    return requestId;
  }

  Future<void> _connectAcceptedBatch(
    List<_BatchFileDescriptor> acceptedDescriptors,
    String friendUid,
    String deviceId, {
    String? friendName,
  }) async {
    _updateBatchStatus(acceptedDescriptors, 'Connecting...');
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

    await _establishConnectionAndSend(
      friendUid,
      deviceId,
      acceptedDescriptors,
      friendName: friendName,
    );
  }
}
