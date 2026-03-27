part of '../friend_share_controller.dart';

extension FriendShareSenderBatchSupport on FriendShareController {
  List<_BatchFileDescriptor> _initialiseBatchDescriptors({
    required List<ShareableFile> files,
    required List<String>? providedIds,
    required String batchId,
    required String friendUid,
    String? friendName,
  }) {
    final descriptors = <_BatchFileDescriptor>[];
    for (var i = 0; i < files.length; i += 1) {
      final file = files[i];
      final transferId = providedIds?[i] ?? _newTransferId(i);
      _cancelScheduledCleanup(transferId);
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
      if (Get.isRegistered<TransferHistoryMetadataService>()) {
        Get.find<TransferHistoryMetadataService>().stageTransfer(
          TransferHistoryMetadata(
            historyId: transferId,
            transferId: transferId,
            batchId: batchId,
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
      descriptors.add(_BatchFileDescriptor(file: file, transferId: transferId));
    }
    return descriptors;
  }

  void _armBatchCancelAction(
    List<_BatchFileDescriptor> descriptors,
    String friendUid,
    String requestId,
  ) {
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
  }

  void _retryBatch(
    List<_BatchFileDescriptor> descriptors,
    String friendUid, {
    String? friendName,
    String label = 'Retry batch',
  }) {
    final ids = descriptors.map((d) => d.transferId).toList(growable: false);
    _setRetryActions(
      ids,
      label: label,
      onRetry: () => sendBatchToFriend(
        descriptors.map((d) => d.file).toList(),
        friendUid,
        friendName: friendName,
        transferIds: ids,
      ),
    );
  }

  void _updateBatchStatus(
      List<_BatchFileDescriptor> descriptors, String status) {
    for (final desc in descriptors) {
      _update(desc.transferId, status: status);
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
