part of '../remote_share_workflow.dart';

final Expando<Map<String, DateTime>> _remoteTransferStartedAt =
    Expando<Map<String, DateTime>>();

Map<String, DateTime> _remoteTransferStartTimesFor(
  _RemoteShareStateMixin controller,
) {
  return _remoteTransferStartedAt[controller] ??= <String, DateTime>{};
}

Duration? _remoteTransferEtaFor(
  _RemoteShareStateMixin controller,
  String transferId,
  double progress,
) {
  if (progress <= 0 || progress >= 1) {
    return progress >= 1 ? Duration.zero : null;
  }
  final startedAt = _remoteTransferStartTimesFor(controller)[transferId];
  if (startedAt == null) return null;
  final elapsed = DateTime.now().difference(startedAt);
  if (elapsed.inMilliseconds <= 0) return null;
  final remainingMillis =
      (elapsed.inMilliseconds * ((1 / progress) - 1)).round();
  if (remainingMillis <= 0) return null;
  return Duration(milliseconds: remainingMillis);
}

mixin _RemoteShareTransferMixin on _RemoteShareStateMixin {
  @override
  void _addTransfer(ActiveTransfer transfer) {
    final startedAt = _remoteTransferStartTimesFor(this);
    while (_activeRemoteTransfers.length >= _maxTransfers) {
      final oldest = _activeRemoteTransfers.first;
      final id = oldest.id;
      _transferCleanupTimers[id]?.cancel();
      _transferCleanupTimers.remove(id);
      startedAt.remove(id);

      // Cancel the evicted transfer and log to history.
      unawaited((this as SmartTransferRemoteGateway).cancelTransfer(id));
      if (Zap.isRegistered<TransferHistoryMetadataService>()) {
        Zap.find<TransferHistoryMetadataService>().attachToHistory(
          id,
          transferId: id,
          completedAt: DateTime.now(),
          workflowStatus: TransferWorkflowStatus.failed,
          status: 'failed',
          detail: 'Evicted: maximum active remote transfers reached.',
        );
      }
      AppToast.error(
        'Transfer evicted',
        detail:
            'Maximum limit of $_maxTransfers active remote transfers reached. The oldest transfer was cancelled.',
      );

      _activeRemoteTransfers.removeAt(0);
    }
    startedAt.putIfAbsent(transfer.id, DateTime.now);
    _activeRemoteTransfers.add(transfer);
    final transferId = transfer.id;
    Zap.log('RemoteShareTransfer: added'
        ' id=$transferId'
        ' file=${transfer.fileName}'
        ' status=${transfer.status}'
        ' isDownload=${transfer.isDownload}');
    _telemetry.event(transferId, 'ui_transfer_added', data: {
      'status': transfer.status,
      'fileName': transfer.fileName,
      'isDownload': transfer.isDownload,
    });
  }

  @override
  void _updateTransfer(String transferId,
      {String? status,
      double? progress,
      String? detail,
      String? targetLabel,
      int? batchIndex,
      int? batchCount,
      int? transferredBytes,
      int? totalBytes,
      TransferUiPhase? phase}) {
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == transferId);
    if (idx == -1) return;
    if (progress != null) {
      _remoteTransferStartTimesFor(this).putIfAbsent(transferId, DateTime.now);
    }
    final current = _activeRemoteTransfers[idx];
    if (current.phase.isTerminal && (phase == null || !phase.isTerminal)) {
      return;
    }
    if (current.progress >= 1.0 && (progress != null && progress < 1.0)) {
      return;
    }
    final previousStatus = current.status;
    final previousDetail = current.detail;
    _activeRemoteTransfers[idx] = current.copyWith(
      status: status,
      progress: progress,
      detail: detail,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      transferredBytes: transferredBytes,
      totalBytes: totalBytes,
      etaRemaining: progress == null
          ? null
          : _remoteTransferEtaFor(this, transferId, progress),
      phase: phase,
    );
    if ((status != null && status != previousStatus) ||
        (detail != null && detail != previousDetail) ||
        progress == 1.0) {
      Zap.log('RemoteShareTransfer: updated'
          ' id=$transferId'
          ' status=${status ?? previousStatus}'
          ' detail=${detail ?? previousDetail}'
          ' progress=${progress ?? _activeRemoteTransfers[idx].progress}');
      _telemetry.event(transferId, 'ui_transfer_updated', data: {
        if (status != null) 'status': status,
        if (detail != null) 'detail': detail,
        if (progress != null) 'progress': progress,
      });
    }
  }

  @override
  void _setTransferActions(String transferId,
      {String? primaryLabel,
      VoidCallback? primaryAction,
      String? secondaryLabel,
      VoidCallback? secondaryAction}) {
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == transferId);
    if (idx == -1) return;
    final current = _activeRemoteTransfers[idx];
    final hasPrimary = primaryLabel != null && primaryAction != null;
    final hasSecondary = secondaryLabel != null && secondaryAction != null;
    if (!hasPrimary && !hasSecondary) {
      _activeRemoteTransfers[idx] = current.copyWith(clearActions: true);
      return;
    }
    _activeRemoteTransfers[idx] = current.copyWith(clearActions: true).copyWith(
          actionLabel: primaryLabel,
          action: primaryAction,
          secondaryActionLabel: secondaryLabel,
          secondaryAction: secondaryAction,
        );
  }

  @override
  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers[transferId]?.cancel();
    _transferRuntimeOwners.remove(transferId);
    unawaited(_runtimeWatchHandles.remove(transferId)?.cancel() ??
        Future<void>.value());
    _transferCleanupTimers[transferId] = Timer(
      TransferProgressService.defaultTerminalRetention,
      () {
        _activeRemoteTransfers.removeWhere((t) => t.id == transferId);
        _transferCleanupTimers.remove(transferId);
        _transferSessionIds.remove(transferId);
        _remoteTransferStartTimesFor(this).remove(transferId);
        Zap.log('Auto-removed transfer: $transferId');
        _telemetry.event(transferId, 'ui_transfer_removed');
      },
    );
  }

  @override
  String? _firstActiveDownloadId() {
    for (final transfer in _activeRemoteTransfers) {
      if (!transfer.isDownload) continue;
      if (!TransferStringUtils.isTerminalStatus(transfer.status)) {
        return transfer.id;
      }
    }
    return null;
  }

  @override
  void _applyRateLimitToTransfer(
    String transferId,
    String targetUid, {
    Duration? retryAfter,
    required bool serverTriggered,
  }) {
    if (serverTriggered) _requestService.markRateLimited(targetUid);
    final wait = retryAfter ?? _requestService.rateLimitRemaining(targetUid);
    final waitLabel = wait != null ? _formatRateLimitWait(wait) : 'a moment';
    final status =
        wait != null ? 'Rate limited (retry in $waitLabel)' : 'Rate limited';
    final detail = wait != null
        ? 'Retry in $waitLabel'
        : (serverTriggered ? 'Server rate limit' : 'Client rate limit');
    _updateTransfer(transferId, status: status, detail: detail);
    _scheduleTransferCleanup(transferId);
    _telemetry.end(transferId, 'rate-limited', data: {
      'retryAfterSeconds': wait?.inSeconds,
      'source': serverTriggered ? 'server' : 'client',
    });
    final windowMinutes = _requestService.clientRateLimitWindow.inMinutes;
    final windowLabel =
        windowMinutes <= 1 ? 'minute' : '$windowMinutes minutes';
    AppToast.info(
      'Rate limit reached',
      detail:
          'You can send up to ${_requestService.clientRateLimitMax} request(s) '
          'per $windowLabel to the same recipient. Try again in $waitLabel.',
    );
  }

  @override
  String _formatRateLimitWait(Duration wait) {
    final seconds = wait.inSeconds;
    if (seconds <= 0) return 'a moment';
    if (seconds < 60) return '${seconds}s';
    return '${(seconds / 60).ceil()}m';
  }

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
        if (index != -1 && _activeRemoteTransfers[index].phase.isTerminal) {
          return;
        }
        final phase = transferRuntimeUiPhase(snapshot);
        _updateTransfer(
          transferId,
          progress: snapshot.progress,
          status: transferRuntimeStatusLabel(snapshot),
          detail: snapshot.failureReason,
          transferredBytes: snapshot.bytesTransferred,
          totalBytes: snapshot.totalBytes,
          phase: phase,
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
