part of '../friend_share_controller.dart';

extension FriendShareSenderSingleSupport on FriendShareController {
  void _prepareSingleSendTransfer({
    required ShareableFile file,
    required String friendUid,
    required String transferId,
    String? friendName,
  }) {
    if (!_transfers.containsKey(transferId)) {
      _addTransfer(transferId, file.name, isDownload: false);
    }
    _setAction(transferId);
    _update(transferId, status: 'Preparing...');
    _telemetry.start(transferId, type: 'friend_send', context: {
      'friendUid': friendUid,
      if (friendName != null) 'friendName': friendName,
      'fileName': file.name,
      'fileSize': file.size,
    });
    if (!Get.isRegistered<TransferHistoryMetadataService>()) return;
    Get.find<TransferHistoryMetadataService>().stageTransfer(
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

  void _retrySingleSend(
    ShareableFile file,
    String friendUid,
    String transferId, {
    String? friendName,
    String label = 'Retry',
  }) {
    _setRetryActions(
      [transferId],
      label: label,
      onRetry: () => sendToFriend(
        file,
        friendUid,
        friendName: friendName,
        transferId: transferId,
      ),
    );
  }

  Future<String> _createSingleRequest({
    required ShareableFile file,
    required _BatchFileDescriptor descriptor,
    required String friendUid,
    required String transferId,
  }) async {
    _update(transferId, status: 'Creating request...');
    unawaited(
      _nudgeFriend(friendUid, file.name).then((_) {
        _telemetry.event(transferId, 'friend_nudged', data: {
          'friendUid': friendUid,
        });
      }).catchError((Object error, StackTrace stackTrace) {
        _telemetry.event(transferId, 'friend_nudge_failed', data: {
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
          senderTransferId: transferId,
          relativePath: file.normalizedRelativePath,
          sha256: descriptor.checksumSha256,
        ),
      ],
    );
    _requestService.recordRequestSent(friendUid);
    _telemetry
        .event(transferId, 'request_sent', data: {'requestId': requestId});
    return requestId;
  }

  Future<void> _connectAcceptedSingle({
    required ShareableFile file,
    required _BatchFileDescriptor descriptor,
    required String friendUid,
    required String deviceId,
    required String transferId,
    String? friendName,
  }) async {
    _update(transferId, status: 'Connecting...');
    if (_deviceService.currentDeviceId == null) {
      await _failSingleSend(
        file: file,
        friendUid: friendUid,
        transferId: transferId,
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
      deviceId,
      [descriptor],
      friendName: friendName,
    );
  }

  Future<void> _failSingleSend({
    required ShareableFile file,
    required String friendUid,
    required String transferId,
    String? friendName,
    required String status,
    required String detail,
    required String telemetryEnd,
    Map<String, Object?>? telemetryData,
    bool cancelProgress = true,
    bool scheduleCleanup = false,
    String retryLabel = 'Retry',
    String? toastTitle,
    String? toastDetail,
  }) async {
    _update(transferId, status: status, detail: detail);
    _updateFriendRecovery([transferId], status: status, detail: detail);
    if (cancelProgress) {
      await _progressService.markCancelled(transferId);
    }
    if (scheduleCleanup) {
      _scheduleCleanup(transferId);
    }
    _retrySingleSend(
      file,
      friendUid,
      transferId,
      friendName: friendName,
      label: retryLabel,
    );
    if (toastTitle != null) {
      if (toastTitle.contains('timed out')) {
        AppToast.error(toastTitle, detail: toastDetail);
      } else if (toastTitle.contains('failed')) {
        AppToast.error(toastTitle, detail: toastDetail);
      } else {
        AppToast.info(toastTitle, detail: toastDetail);
      }
    }
    _telemetry.end(transferId, telemetryEnd, data: telemetryData ?? const {});
  }
}
