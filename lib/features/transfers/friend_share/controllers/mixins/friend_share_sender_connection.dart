part of '../friend_share_workflow.dart';

extension FriendShareSenderConnection on FriendShareWorkflow {
  Future<bool> _streamFilesOverConnection(
    List<_BatchFileDescriptor> files,
    String friendUid,
    String acceptedDeviceId,
    String sessionId, {
    String? friendName,
  }) async {
    var allSucceeded = true;
    for (final (_, desc) in files.indexed) {
      await _beginFriendFileSend(desc);
      try {
        _telemetry.event(desc.transferId, 'send_started', data: {
          'sessionId': sessionId,
          'targetDeviceId': acceptedDeviceId,
        });
        final finalization = await _webRTCManager.sendData(
          contentKind: desc.file.contentKind,
          transferId: desc.transferId,
          transferSessionId: sessionId,
          name: desc.file.name,
          size: desc.file.size,
          relativePath: desc.file.normalizedRelativePath,
          sha256: desc.checksumSha256,
          computeSha256: () => _ensureChecksum(desc),
          sourcePath: desc.file.path,
          createStream: desc.file.openRead,
        );
        if (finalization.isCompleted) {
          await _completeFriendFileSend(desc, acceptedDeviceId);
        } else {
          await _rejectFriendFileSend(desc, acceptedDeviceId, finalization);
        }
      } on WebRTCTransferCancelledException catch (e) {
        await _cancelFriendFileSends(files, desc, e.finalization);
        return false;
      } catch (e) {
        allSucceeded = false;
        await _failFriendFileSend(desc, friendUid, friendName, e);
      }
    }
    return allSucceeded;
  }

  Future<void> _beginFriendFileSend(_BatchFileDescriptor desc) async {
    _update(
      desc.transferId,
      status: 'Sending…',
      targetLabel: desc.targetLabel,
      batchIndex: desc.batchIndex,
      batchCount: desc.batchCount,
      phase: TransferUiPhase.transferring,
    );
    _setLiveCancelAction(desc.transferId);
    if (Zap.isRegistered<NotificationService>()) {
      await Zap.find<NotificationService>().showTransferStartedNotification(
        transferId: desc.transferId,
        fileName: desc.file.name,
        isDownload: false,
        status: 'Starting transfer…',
        detail: AppCopy.text('uie182a7a6'),
        stage: TransferNotificationStage.transferring,
      );
    }
  }

  Future<void> _completeFriendFileSend(
    _BatchFileDescriptor desc,
    String acceptedDeviceId,
  ) async {
    await _progressService.markDone(desc.transferId);
    _update(
      desc.transferId,
      status: 'Completed',
      progress: 1.0,
      etaRemaining: Duration.zero,
      targetLabel: desc.targetLabel,
      batchIndex: desc.batchIndex,
      batchCount: desc.batchCount,
      phase: TransferUiPhase.completed,
    );
    if (Zap.isRegistered<NotificationService>()) {
      // An OS notification must not hold the next queued transfer after
      // the recipient has already confirmed that this file was saved.
      unawaited(Future<void>.sync(
          () => Zap.find<NotificationService>().completeTransferNotification(
                transferId: desc.transferId,
                fileName: desc.file.name,
                isDownload: false,
                detail: AppCopy.text('ui5bfa2ae0'),
              )).catchError((Object error) {
        Zap.log('FriendShare: completion notification failed: $error');
      }));
    }
    _clearFriendRecovery([desc.transferId]);
    _scheduleCleanup(desc.transferId);
    _releaseTransferAdmissionFor(
      desc.transferId,
      reason: 'friend_send_completed',
    );
    _telemetry.end(desc.transferId, 'completed', data: {
      'targetDeviceId': acceptedDeviceId,
    });
  }

  /// The recipient skipped the file or could not save it.
  Future<void> _rejectFriendFileSend(
    _BatchFileDescriptor desc,
    String acceptedDeviceId,
    WebRTCTransferFinalization finalization,
  ) async {
    if (finalization.isSkipped) {
      await _progressService.markSkipped(
        desc.transferId,
        detail: finalization.detail,
      );
    } else {
      await _progressService.markFailed(
        desc.transferId,
        finalization.detail ?? 'Recipient could not save the file.',
      );
    }
    _update(
      desc.transferId,
      status: finalization.isSkipped
          ? 'Skipped existing file'
          : 'Failed to save file',
      progress: 1.0,
      detail: finalization.detail,
      targetLabel: desc.targetLabel,
      batchIndex: desc.batchIndex,
      batchCount: desc.batchCount,
      etaRemaining: Duration.zero,
      phase: finalization.isSkipped
          ? TransferUiPhase.completed
          : TransferUiPhase.failed,
    );
    if (Zap.isRegistered<NotificationService>()) {
      if (finalization.isSkipped) {
        await Zap.find<NotificationService>().skipTransferNotification(
          transferId: desc.transferId,
          fileName: desc.file.name,
          isDownload: false,
          detail: finalization.detail,
        );
      } else {
        await Zap.find<NotificationService>().failTransferNotification(
          transferId: desc.transferId,
          fileName: desc.file.name,
          isDownload: false,
          status: 'Recipient could not save the file',
          detail: finalization.detail,
        );
      }
    }
    _scheduleCleanup(desc.transferId);
    _releaseTransferAdmissionFor(
      desc.transferId,
      reason: finalization.isSkipped
          ? 'friend_send_skipped'
          : 'friend_send_save_failed',
    );
    _telemetry.end(
      desc.transferId,
      finalization.isSkipped ? 'skipped' : 'failed',
      data: {
        'targetDeviceId': acceptedDeviceId,
        if (finalization.detail != null) 'detail': finalization.detail,
      },
    );
  }

  /// A cancel ends the file in flight and every later one in the batch.
  Future<void> _cancelFriendFileSends(
    List<_BatchFileDescriptor> files,
    _BatchFileDescriptor desc,
    WebRTCTransferFinalization finalization,
  ) async {
    for (final cancelled
        in files.skipWhile((item) => item.transferId != desc.transferId)) {
      await _progressService.markCancelled(cancelled.transferId);
      _clearFriendRecovery([cancelled.transferId]);
      _handleTransferFinalized(
        WebRTCTransferFinalization(
          transferId: cancelled.transferId,
          status: 'cancelled',
          detail: finalization.detail ??
              (finalization.actor != null
                  ? AppCopy.text(
                      'ui93faae63', [(finalization.actor).toString()])
                  : AppCopy.text('ui7cbb7401')),
          actor: finalization.actor,
          reason: finalization.reason,
        ),
      );
    }
  }

  Future<void> _failFriendFileSend(
    _BatchFileDescriptor desc,
    String friendUid,
    String? friendName,
    Object error,
  ) async {
    _update(
      desc.transferId,
      status: 'Failed (send)',
      detail: error.toString(),
      targetLabel: desc.targetLabel,
      batchIndex: desc.batchIndex,
      batchCount: desc.batchCount,
      phase: TransferUiPhase.failed,
    );
    _updateFriendRecovery(
      [desc.transferId],
      status: 'Failed (send)',
      detail: error.toString(),
    );
    await _progressService.markFailed(desc.transferId, error.toString());
    if (Zap.isRegistered<NotificationService>()) {
      await Zap.find<NotificationService>().failTransferNotification(
        transferId: desc.transferId,
        fileName: desc.file.name,
        isDownload: false,
        status: 'Transfer failed',
        detail: error.toString(),
      );
    }
    _scheduleCleanup(desc.transferId);
    _setRetryActions(
      [desc.transferId],
      onRetry: () => sendToFriend(
        desc.file,
        friendUid,
        friendName: friendName,
        transferId: desc.transferId,
      ),
    );
    _releaseTransferAdmissionFor(
      desc.transferId,
      reason: 'friend_send_failed',
    );
    _telemetry
        .end(desc.transferId, 'failed', data: {'error': error.toString()});
  }
}
