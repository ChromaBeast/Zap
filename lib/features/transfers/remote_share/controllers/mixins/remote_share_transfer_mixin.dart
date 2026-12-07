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
  /// Shows [transfer], replacing any card with the same id. A retry reuses the
  /// failed attempt's id: appending would leave two cards, and every update
  /// would land on the old terminal one and be dropped, freezing the new card.
  @override
  void _addTransfer(ActiveTransfer transfer) {
    final startedAt = _remoteTransferStartTimesFor(this);
    final existing =
        _activeRemoteTransfers.indexWhere((item) => item.id == transfer.id);
    if (existing != -1) {
      startedAt[transfer.id] = DateTime.now();
      _activeRemoteTransfers[existing] = transfer;
      Zap.log('RemoteShareTransfer: restarted'
          ' id=${transfer.id} status=${transfer.status}');
      _telemetry.event(transfer.id, 'ui_transfer_restarted', data: {
        'status': transfer.status,
        'isDownload': transfer.isDownload,
      });
      return;
    }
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
          detail: AppCopy.text('uic66ecba3'),
        );
      }
      AppToast.error(
        AppCopy.text('ui9710b1e6'),
        detail: AppCopy.text('ui222d636a', [(_maxTransfers).toString()]),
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
      TransferUiPhase? phase,
      TransferFailureReason? failureReason}) {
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
      failureReason: failureReason,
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
      VoidCallback? secondaryAction,
      TransferActionKind? primaryKind,
      TransferActionKind? secondaryKind}) {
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
          actionKind: primaryKind,
          secondaryActionKind: secondaryKind,
        );
  }

  @override
  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers[transferId]?.cancel();
    _transferRuntimeOwners.remove(transferId);
    unawaited(_runtimeWatchHandles.remove(transferId)?.cancel() ??
        Future<void>.value());
    final phase = _activeRemoteTransfers
        .firstWhereOrNull((t) => t.id == transferId)
        ?.phase;
    _transferCleanupTimers[transferId] = Timer(
      TransferProgressService.terminalRetentionFor(phase),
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
      AppCopy.text('ui81d492e6'),
      detail: AppCopy.text('ui2bdd8816', [
        (_requestService.clientRateLimitMax).toString(),
        (windowLabel).toString(),
        (waitLabel).toString()
      ]),
    );
  }

  @override
  String _formatRateLimitWait(Duration wait) {
    final seconds = wait.inSeconds;
    if (seconds <= 0) return 'a moment';
    if (seconds < 60) return '${seconds}s';
    return '${(seconds / 60).ceil()}m';
  }
}
