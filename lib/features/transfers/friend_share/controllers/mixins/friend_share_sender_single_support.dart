part of '../friend_share_workflow.dart';

extension FriendShareSenderSingleSupport on FriendShareWorkflow {
  void _prepareSingleSendTransfer({
    required ShareableFile file,
    required String friendUid,
    required String transferId,
    String? friendName,
  }) {
    if (!_transfers.containsKey(transferId)) {
      final targetLabel = friendName ?? friendUid;
      _addTransfer(
        transferId,
        file.name,
        isDownload: false,
        targetLabel: targetLabel,
        batchIndex: 1,
        batchCount: 1,
        phase: TransferUiPhase.preparing,
      );
    }
    _setAction(transferId);
    _update(
      transferId,
      status: 'Preparing…',
      phase: TransferUiPhase.preparing,
    );
    _telemetry.start(transferId, type: 'friend_send', context: {
      'friendUid': friendUid,
      if (friendName != null) 'friendName': friendName,
      'fileName': file.name,
      'fileSize': file.size,
    });
    if (!Zap.isRegistered<TransferHistoryMetadataService>()) return;
    Zap.find<TransferHistoryMetadataService>().stageTransfer(
      TransferHistoryMetadata(
        historyId: transferId,
        transferId: transferId,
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

  Future<String> _createSingleRequest({
    required ShareableFile file,
    required _BatchFileDescriptor descriptor,
    required String friendUid,
    required String transferId,
    String? friendName,
  }) async {
    _update(
      transferId,
      status: 'Creating request…',
      targetLabel: friendName ?? friendUid,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.waiting,
    );
    _watchTransferRuntime(
      transferId: transferId,
      senderUid: _authService.currentUser?.uid ?? '',
    );
    final dispatch = await _orchestration.ensureFriendRequest(
      recipientUid: friendUid,
      fileName: file.name,
      fileSize: file.size,
      senderTransferId: transferId,
      files: [
        TransferRequestFile(
          fileName: file.name,
          fileSize: file.size,
          senderTransferId: transferId,
          relativePath: file.normalizedRelativePath,
          sha256: descriptor.checksumSha256,
        ),
      ],
      sendNudge: (requestId) async {
        await _nudgeFriend(
          friendUid,
          file.name,
          requestId: requestId,
          fileCount: 1,
          totalSize: file.size,
        );
        _telemetry.event(transferId, 'friend_nudged', data: {
          'friendUid': friendUid,
          'requestId': requestId,
        });
      },
    );
    final requestId = dispatch.requestId;
    _telemetry.event(transferId, 'request_sent', data: {
      'requestId': requestId,
      'reusedExisting': dispatch.reusedExisting,
    });
    return requestId;
  }

  Future<void> _connectAcceptedSingle({
    required ShareableFile file,
    required _BatchFileDescriptor descriptor,
    required String friendUid,
    required String deviceId,
    required String transferId,
    required String requestId,
    String? friendName,
  }) async {
    _update(
      transferId,
      status: 'Connecting…',
      targetLabel: friendName ?? friendUid,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.transferring,
    );
    unawaited(_progressService.markAccepted(transferId));
    unawaited(_progressService.markConnecting(transferId));
    if (_deviceService.currentDeviceId == null) {
      await _failSingleSend(
        file: file,
        friendUid: friendUid,
        transferId: transferId,
        friendName: friendName,
        status: 'Failed (prepare)',
        detail: AppCopy.text('uifc966021'),
        telemetryEnd: 'no-device-id',
        cancelProgress: false,
      );
      return;
    }

    // Ensure the background checksum is resolved before we open the data
    // channel. The isolate was primed at send-time and has had at least the
    // acceptance wait + ICE negotiation time to finish.
    await _ensureChecksum(descriptor);
    await _establishConnectionAndSend(
      friendUid,
      deviceId,
      [descriptor],
      requestId: requestId,
      friendName: friendName,
    );
  }
}
