part of '../remote_share_workflow.dart';

Future<bool> _sendDirectTransferEntries(
  _DirectTransferBatchRuntime runtime,
  DirectTransferConnection connection,
) async {
  final controller = runtime.controller;
  for (var i = 0; i < runtime.entries.length; i += 1) {
    final entry = runtime.entries[i];
    final skipChecksum = _shouldSkipDirectTransferChecksum(
      controller,
      targetUid: runtime.targetUid,
      sameLocalNetwork: connection.sameLocalNetwork,
    );
    if (!skipChecksum && i + 1 < runtime.entries.length) {
      _primeDirectTransferChecksum(runtime.entries[i + 1]);
    }

    controller._currentTransferId = entry.transferId;
    controller._updateTransfer(entry.transferId, status: 'Sending...');
    controller._setLiveCancelAction(entry.transferId);

    for (var j = i + 1; j < runtime.entries.length; j += 1) {
      final queued = runtime.entries[j].transferId;
      controller._updateTransfer(
        queued,
        status: 'Queued in batch...',
        detail: 'Waiting for the active connection.',
      );
      if (controller._transferSessionIds.containsKey(queued)) {
        controller._setLiveCancelAction(queued);
      }
    }

    try {
      String? checksumSha256;
      if (!skipChecksum) {
        try {
          checksumSha256 = await _resolveDirectTransferChecksum(entry);
        } catch (e) {
          checksumSha256 = null;
          AppResources.log('Direct transfer checksum failed for ${entry.file.name}: $e');
          controller._telemetry.event(
            entry.transferId,
            'checksum_failed',
            data: {'error': e.toString()},
          );
        }
      }

      controller._telemetry.event(entry.transferId, 'send_started', data: {
        'fileName': entry.file.name,
        'fileSize': entry.file.size,
        'sessionId': connection.sessionId,
        'sameLocalNetwork': connection.sameLocalNetwork,
        'effectivePreference': connection.effectivePreference.name,
        'connectionProfile': connection.connectionProfile.name,
        'batchSize': runtime.entries.length,
        'batchIndex': i + 1,
        'checksumEnabled': checksumSha256 != null,
      });

      final finalization = await controller._webRTCManager.sendData(
        transferId: entry.transferId,
        transferSessionId: connection.sessionId,
        name: entry.file.name,
        size: entry.file.size,
        relativePath: entry.file.normalizedRelativePath,
        sha256: checksumSha256,
        sourcePath: entry.file.path,
        createStream: (offset) => _createDirectTransferStream(entry, offset),
      );

      runtime.remainingIds.remove(entry.transferId);
      if (finalization.isCompleted) {
        await controller._progressService.markDone(entry.transferId);
        controller._updateTransfer(
          entry.transferId,
          status: 'Completed',
          progress: 1.0,
          phase: TransferUiPhase.completed,
        );
        if (AppResources.isRegistered<NotificationService>()) {
          await AppResources.find<NotificationService>().completeTransferNotification(
            transferId: entry.transferId,
            fileName: entry.file.name,
            isDownload: false,
            detail: 'Recipient confirmed the file was saved.',
          );
        }
        controller._clearRemoteRecovery([entry.transferId]);
        controller._scheduleTransferCleanup(entry.transferId);
        controller._telemetry.end(entry.transferId, 'completed');
      } else {
        if (finalization.isSkipped) {
          await controller._progressService.markSkipped(
            entry.transferId,
            detail: finalization.detail,
          );
        } else {
          await controller._progressService.markFailed(
            entry.transferId,
            finalization.detail ?? 'Recipient could not save the file.',
          );
        }
        controller._updateTransfer(
          entry.transferId,
          status: finalization.isSkipped
              ? 'Skipped existing file'
              : 'Failed to save file',
          progress: 1.0,
          detail: finalization.detail,
          phase: finalization.isSkipped
              ? TransferUiPhase.completed
              : TransferUiPhase.failed,
        );
        controller._telemetry.end(
          entry.transferId,
          finalization.isSkipped ? 'skipped' : 'failed',
          data: {
            if (finalization.detail != null) 'detail': finalization.detail,
          },
        );
        if (AppResources.isRegistered<NotificationService>()) {
          if (finalization.isSkipped) {
            await AppResources.find<NotificationService>().skipTransferNotification(
              transferId: entry.transferId,
              fileName: entry.file.name,
              isDownload: false,
              detail: finalization.detail,
            );
          } else {
            await AppResources.find<NotificationService>().failTransferNotification(
              transferId: entry.transferId,
              fileName: entry.file.name,
              isDownload: false,
              status: 'Recipient could not save the file',
              detail: finalization.detail,
            );
          }
        }
        controller._scheduleTransferCleanup(entry.transferId);
      }

      if (controller._currentTransferId == entry.transferId) {
        controller._currentTransferId = null;
      }
    } on WebRTCTransferCancelledException catch (e) {
      final finalization = e.finalization;
      for (final cancelled in runtime.entries.skip(i)) {
        runtime.remainingIds.remove(cancelled.transferId);
        await controller._progressService.markCancelled(
          cancelled.transferId,
          actor: finalization.actor ?? 'sender',
        );
        controller._handleTransferFinalized(
          WebRTCTransferFinalization(
            transferId: cancelled.transferId,
            status: 'cancelled',
            detail: cancelled.transferId == entry.transferId
                ? finalization.detail
                : 'Batch cancelled by the user.',
            actor: finalization.actor,
            reason: finalization.reason,
          ),
        );
      }
      return false;
    } catch (e) {
      final failedEntries = runtime.entries.skip(i).toList(growable: false);
      for (final failed in failedEntries) {
        await controller._progressService.markFailed(
          failed.transferId,
          e.toString(),
        );
      }
      runtime.failRemaining(
        failedEntries: failedEntries,
        status: 'Failed (send)',
        detail: e.toString(),
        telemetryEnd: 'failed',
        toastTitle: 'Transfer failed',
      );
      return false;
    }
  }

  return true;
}

Stream<List<int>> _createDirectTransferStream(
  _DirectTransferBatchEntry entry,
  int offset,
) {
  if (kIsWeb) {
    final readStream = entry.file.file.readStream;
    if (readStream != null) return readStream;
    final bytes = entry.file.file.bytes;
    if (bytes == null) {
      throw StateError(
        'Selected web file data is unavailable. Please reselect the file.',
      );
    }
    return Stream.value(bytes.toList());
  }
  return File(entry.file.path!).openRead(offset);
}
