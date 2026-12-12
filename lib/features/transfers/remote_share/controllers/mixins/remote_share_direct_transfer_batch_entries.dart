part of '../remote_share_workflow.dart';

Future<bool> _sendDirectTransferEntries(
  _DirectTransferBatchRuntime runtime,
  DirectTransferConnection connection,
) async {
  final controller = runtime.controller;
  _queueDirectTransferEntries(runtime);

  for (var i = 0; i < runtime.entries.length; i += 1) {
    final entry = runtime.entries[i];
    final skipChecksum = _shouldSkipDirectTransferChecksum(
      controller,
      targetUid: runtime.targetUid,
      sameLocalNetwork: connection.sameLocalNetwork,
    );
    // A peer that reads trailer digests gets one hashed during the send, so
    // pre-hashing the next file would only compete with it for the disk.
    final trailerHash = !skipChecksum &&
        controller._webRTCManager.peerSupportsTrailerHash(connection.sessionId);
    if (!skipChecksum && !trailerHash && i + 1 < runtime.entries.length) {
      _primeDirectTransferChecksum(runtime.entries[i + 1]);
    }

    controller._currentTransferId = entry.transferId;
    controller._updateTransfer(entry.transferId, status: 'Sending…');
    controller._setLiveCancelAction(entry.transferId);

    try {
      final finalization = await _sendDirectTransferEntry(
        runtime,
        connection,
        i,
        skipChecksum: skipChecksum,
        trailerHash: trailerHash,
      );
      runtime.remainingIds.remove(entry.transferId);
      if (finalization.isCompleted) {
        await _completeDirectTransferEntry(controller, entry);
      } else {
        await _rejectDirectTransferEntry(controller, entry, finalization);
      }

      if (controller._currentTransferId == entry.transferId) {
        controller._currentTransferId = null;
      }
    } on WebRTCTransferCancelledException catch (e) {
      await _cancelDirectTransferEntries(runtime, i, e.finalization);
      return false;
    } on FileSystemException catch (e) {
      await _handleBatchSingleEntryFileError(
        controller: controller,
        runtime: runtime,
        entry: entry,
        error: e,
      );
      continue;
    } catch (e) {
      final failedEntries = runtime.entries.skip(i).toList(growable: false);
      await runtime.failRemaining(
        failedEntries: failedEntries,
        status: 'Failed (send)',
        detail: ErrorFeedbackMapper.toastDetail(e),
        telemetryEnd: 'failed',
        toastTitle: 'Transfer failed',
      );
      return false;
    }
  }

  return true;
}

/// Sets all entries to Queued status once initially to avoid O(N^2) updates.
void _queueDirectTransferEntries(_DirectTransferBatchRuntime runtime) {
  final controller = runtime.controller;
  for (var j = 0; j < runtime.entries.length; j += 1) {
    final queued = runtime.entries[j].transferId;
    controller._updateTransfer(
      queued,
      status: 'Queued in batch…',
      detail: AppCopy.text('uiad97af38'),
    );
    if (controller._transferSessionIds.containsKey(queued)) {
      controller._setLiveCancelAction(queued);
    }
  }
}

Future<WebRTCTransferFinalization> _sendDirectTransferEntry(
  _DirectTransferBatchRuntime runtime,
  DirectTransferConnection connection,
  int index, {
  required bool skipChecksum,
  required bool trailerHash,
}) {
  final controller = runtime.controller;
  final entry = runtime.entries[index];
  Future<String?> computeChecksum() async {
    try {
      return await _resolveDirectTransferChecksum(entry);
    } catch (e) {
      Zap.log('Direct transfer checksum failed for ${entry.file.name}: $e');
      controller._telemetry.event(
        entry.transferId,
        'checksum_failed',
        data: {'error': e.toString()},
      );
      return null;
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
    'batchIndex': index + 1,
    'checksumEnabled': !skipChecksum,
    'trailerHash': trailerHash,
  });

  return controller._webRTCManager.sendData(
    contentKind: entry.file.contentKind,
    transferId: entry.transferId,
    transferSessionId: connection.sessionId,
    name: entry.file.name,
    size: entry.file.size,
    relativePath: entry.file.normalizedRelativePath,
    sha256: skipChecksum ? null : entry.checksumSha256,
    computeSha256: skipChecksum ? null : computeChecksum,
    sourcePath: entry.file.path,
    createStream: (offset) => _createDirectTransferStream(entry, offset),
  );
}

Future<void> _completeDirectTransferEntry(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchEntry entry,
) async {
  await controller._progressService.markDone(entry.transferId);
  controller._updateTransfer(
    entry.transferId,
    status: 'Completed',
    progress: 1.0,
    phase: TransferUiPhase.completed,
  );
  if (Zap.isRegistered<NotificationService>()) {
    await Zap.find<NotificationService>().completeTransferNotification(
      transferId: entry.transferId,
      fileName: entry.file.name,
      isDownload: false,
      detail: AppCopy.text('ui5bfa2ae0'),
    );
  }
  controller._clearRemoteRecovery([entry.transferId]);
  controller._scheduleTransferCleanup(entry.transferId);
  controller._telemetry.end(entry.transferId, 'completed');
}

/// The recipient skipped the file or could not save it.
Future<void> _rejectDirectTransferEntry(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchEntry entry,
  WebRTCTransferFinalization finalization,
) async {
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
  if (Zap.isRegistered<NotificationService>()) {
    if (finalization.isSkipped) {
      await Zap.find<NotificationService>().skipTransferNotification(
        transferId: entry.transferId,
        fileName: entry.file.name,
        isDownload: false,
        detail: finalization.detail,
      );
    } else {
      await Zap.find<NotificationService>().failTransferNotification(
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

/// A cancel ends this and every later entry; only the entry in flight keeps
/// the cancel detail.
Future<void> _cancelDirectTransferEntries(
  _DirectTransferBatchRuntime runtime,
  int index,
  WebRTCTransferFinalization finalization,
) async {
  final controller = runtime.controller;
  final entry = runtime.entries[index];
  for (final cancelled in runtime.entries.skip(index)) {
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
            : AppCopy.text('uidb6dc985'),
        actor: finalization.actor,
        reason: finalization.reason,
      ),
    );
  }
}
