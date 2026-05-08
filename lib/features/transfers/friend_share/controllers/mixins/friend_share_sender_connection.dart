part of '../friend_share_workflow.dart';

extension FriendShareSenderConnection on FriendShareWorkflow {
  Future<void> _establishConnectionAndSend(
    String friendUid,
    String acceptedDeviceId,
    List<_BatchFileDescriptor> files, {
    String? friendName,
  }) async {
    final target = DirectTransferTarget(
      recipientUid: friendUid,
      recipientDeviceId: acceptedDeviceId,
      displayName: friendUid,
      preference: DirectTransferPreference.auto,
    );
    for (final desc in files) {
      _telemetry.event(desc.transferId, 'sender_connect_started', data: {
        'targetDeviceId': acceptedDeviceId,
        'targetUid': friendUid,
      });
    }
    final connection = await _directTransferService.connectToTarget(
      target: target,
      onStatus: (status, {detail}) {
        for (final desc in files) {
          _update(
            desc.transferId,
            status: status,
            detail: detail,
            targetLabel: desc.targetLabel,
            batchIndex: desc.batchIndex,
            batchCount: desc.batchCount,
            phase: status.toLowerCase().contains('wait')
                ? TransferUiPhase.waiting
                : status.toLowerCase().contains('connect')
                    ? TransferUiPhase.preparing
                    : status.toLowerCase().contains('send')
                        ? TransferUiPhase.transferring
                        : null,
          );
          if (_transferSessionIds.containsKey(desc.transferId)) {
            _setLiveCancelAction(desc.transferId);
          }
        }
      },
      onEvent: (event, {data}) {
        _telemetry.event(files.first.transferId, event, data: data ?? const {});
        if (event == 'webrtc_connected') {
          for (final desc in files) {
            _telemetry.event(desc.transferId, 'data_channel_open',
                data: data ?? const {});
          }
        }
        final sessionId = data?['sessionId'] as String?;
        if (event == 'session_created' &&
            sessionId != null &&
            sessionId.isNotEmpty) {
          for (final desc in files) {
            _transferSessionIds[desc.transferId] = sessionId;
            _setLiveCancelAction(desc.transferId);
          }
          final first = files.first;
          _webRTCManager.bindOutgoingTransferToSession(
            transferSessionId: sessionId,
            transferId: first.transferId,
            fileName: first.file.name,
            fileSize: first.file.size,
            sourcePath: first.file.path,
            relativePath: first.file.normalizedRelativePath,
            sha256: first.checksumSha256,
          );
        }
      },
    );
    for (final desc in files) {
      await _progressService.markConnecting(
        desc.transferId,
        routeKind: connection.routeKind,
        connectionSubtype: connection.connectionSubtype,
        fallbackUsed: connection.fallbackUsed,
        fallbackChain: connection.fallbackChain,
        setupLatencyMs: connection.setupLatencyMs,
      );
    }
    var keepWarm = false;
    try {
      final allSucceeded = await _streamFilesOverConnection(
        files,
        friendUid,
        acceptedDeviceId,
        connection.sessionId,
        friendName: friendName,
      );
      if (allSucceeded) {
        keepWarm = true;
        await _directTransferService.retainConnection(
          target: target,
          connection: connection,
        );
      }
    } finally {
      if (!keepWarm) {
        await _directTransferService.closeConnection(
          connection: connection,
          reason: 'friend_batch_finished',
        );
      }
    }
  }

  Future<bool> _streamFilesOverConnection(
    List<_BatchFileDescriptor> files,
    String friendUid,
    String acceptedDeviceId,
    String sessionId, {
    String? friendName,
  }) async {
    var allSucceeded = true;
    for (final (_, desc) in files.indexed) {
      _update(
        desc.transferId,
        status: 'Sending...',
        targetLabel: desc.targetLabel,
        batchIndex: desc.batchIndex,
        batchCount: desc.batchCount,
        phase: TransferUiPhase.transferring,
      );
      _setLiveCancelAction(desc.transferId);
      if (AppResources.isRegistered<NotificationService>()) {
        await AppResources.find<NotificationService>().showTransferStartedNotification(
          transferId: desc.transferId,
          fileName: desc.file.name,
          isDownload: false,
          status: 'Starting transfer...',
          detail: 'Direct connection is open.',
          stage: TransferNotificationStage.transferring,
        );
      }
      try {
        _telemetry.event(desc.transferId, 'send_started', data: {
          'sessionId': sessionId,
          'targetDeviceId': acceptedDeviceId,
        });
        final finalization = await _webRTCManager.sendData(
          transferId: desc.transferId,
          transferSessionId: sessionId,
          name: desc.file.name,
          size: desc.file.size,
          relativePath: desc.file.normalizedRelativePath,
          sha256: desc.checksumSha256,
          sourcePath: desc.file.path,
          createStream: (offset) {
            if (kIsWeb) {
              return desc.file.file.readStream ??
                  Stream.value(desc.file.file.bytes!.toList());
            }
            return File(desc.file.path!).openRead(offset);
          },
        );
        if (finalization.isCompleted) {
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
          if (AppResources.isRegistered<NotificationService>()) {
            await AppResources.find<NotificationService>().completeTransferNotification(
              transferId: desc.transferId,
              fileName: desc.file.name,
              isDownload: false,
              detail: 'Recipient confirmed the file was saved.',
            );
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
        } else {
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
          if (AppResources.isRegistered<NotificationService>()) {
            if (finalization.isSkipped) {
              await AppResources.find<NotificationService>().skipTransferNotification(
                transferId: desc.transferId,
                fileName: desc.file.name,
                isDownload: false,
                detail: finalization.detail,
              );
            } else {
              await AppResources.find<NotificationService>().failTransferNotification(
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
      } on WebRTCTransferCancelledException catch (e) {
        for (final cancelled
            in files.skipWhile((item) => item.transferId != desc.transferId)) {
          await _progressService.markCancelled(cancelled.transferId);
          _clearFriendRecovery([cancelled.transferId]);
          _handleTransferFinalized(
            WebRTCTransferFinalization(
              transferId: cancelled.transferId,
              status: 'cancelled',
              detail: cancelled.transferId == desc.transferId
                  ? e.finalization.detail
                  : 'Batch cancelled by the user.',
              actor: e.finalization.actor,
              reason: e.finalization.reason,
            ),
          );
        }
        return false;
      } catch (e) {
        allSucceeded = false;
        _update(
          desc.transferId,
          status: 'Failed (send)',
          detail: e.toString(),
          targetLabel: desc.targetLabel,
          batchIndex: desc.batchIndex,
          batchCount: desc.batchCount,
          phase: TransferUiPhase.failed,
        );
        _updateFriendRecovery(
          [desc.transferId],
          status: 'Failed (send)',
          detail: e.toString(),
        );
        await _progressService.markFailed(desc.transferId, e.toString());
        if (AppResources.isRegistered<NotificationService>()) {
          await AppResources.find<NotificationService>().failTransferNotification(
            transferId: desc.transferId,
            fileName: desc.file.name,
            isDownload: false,
            status: 'Transfer failed',
            detail: e.toString(),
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
            .end(desc.transferId, 'failed', data: {'error': e.toString()});
      }
    }
    return allSucceeded;
  }
}
