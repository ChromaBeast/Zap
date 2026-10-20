part of '../remote_share_workflow.dart';

mixin _RemoteShareRuntimeMixin on _RemoteShareStateMixin {
  @override
  void _watchTransferRuntime({
    required String transferId,
    required String senderUid,
  }) {
    _transferRuntimeOwners[transferId] = senderUid;
    unawaited(_runtimeWatchHandles.remove(transferId)?.cancel() ??
        Future<void>.value());
    _runtimeWatchHandles[transferId] = _progressService.watchRuntime(
      senderUid: senderUid,
      transferId: transferId,
      onSnapshot: (snapshot) {
        final index =
            _activeRemoteTransfers.indexWhere((item) => item.id == transferId);
        if (index == -1) return;
        final current = _activeRemoteTransfers[index];
        if (current.phase.isTerminal) return;
        final phase = transferRuntimeUiPhase(snapshot);
        // Cloud snapshots describe the sender's count and can arrive after
        // newer local callbacks. Each active endpoint owns its byte progress;
        // the receiver must never substitute bytes queued by the sender.
        final activeLocally = current.phase == TransferUiPhase.transferring ||
            current.phase == TransferUiPhase.verifying;
        final localBytes = current.isDownload || activeLocally;
        final keepLocalPhase = activeLocally && !phase.isTerminal;
        _updateTransfer(
          transferId,
          progress: localBytes ? null : snapshot.progress,
          status: keepLocalPhase
              ? current.status
              : transferRuntimeStatusLabel(snapshot),
          detail: snapshot.failureReason,
          transferredBytes: localBytes ? null : snapshot.bytesTransferred,
          totalBytes: snapshot.totalBytes,
          phase: keepLocalPhase ? current.phase : phase,
        );
        if (phase.isTerminal) {
          _setTransferActions(transferId);
          _scheduleTransferCleanup(transferId);
          _telemetry.end(
            transferId,
            phase == TransferUiPhase.completed ? 'completed' : 'failed',
          );
        } else {
          _setLiveCancelAction(transferId);
        }
      },
      onError: (Object error) {
        final index =
            _activeRemoteTransfers.indexWhere((item) => item.id == transferId);
        if (index == -1 || _activeRemoteTransfers[index].phase.isTerminal) {
          return;
        }
        if (error is TimeoutException) {
          final hasActiveTransfer = _activeRemoteTransfers.any(
            (t) =>
                t.phase == TransferUiPhase.transferring ||
                t.phase == TransferUiPhase.verifying,
          );
          if (hasActiveTransfer) {
            _watchTransferRuntime(
              transferId: transferId,
              senderUid: senderUid,
            );
            return;
          }
        }
        _updateTransfer(
          transferId,
          status: 'Transfer unavailable',
          detail: error.toString(),
          phase: TransferUiPhase.failed,
        );
      },
    );
  }
}
