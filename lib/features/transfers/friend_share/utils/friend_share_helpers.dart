part of '../controllers/friend_share_workflow.dart';

extension FriendShareHelpers on FriendShareWorkflow {
  Duration? _etaRemainingForProgress(String transferId, double progress) {
    final startedAt = _transferStartedAt[transferId];
    if (startedAt == null || progress <= 0 || progress >= 1) return null;
    final elapsed = DateTime.now().difference(startedAt);
    if (elapsed.inMilliseconds <= 0) return null;
    final remainingMillis =
        (elapsed.inMilliseconds * ((1 / progress) - 1)).round();
    if (remainingMillis <= 0) return null;
    return Duration(milliseconds: remainingMillis);
  }

  void _addTransfer(
    String id,
    String fileName, {
    required bool isDownload,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
    TransferUiPhase? phase,
  }) {
    if (_transfers.length >= 10) {
      _transfers.remove(_transfers.keys.first);
    }
    _transferStartedAt[id] = DateTime.now();
    _transfers[id] = ActiveTransfer(
      id: id,
      fileName: fileName,
      status: 'Initialising…',
      progress: 0.0,
      isDownload: isDownload,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      etaRemaining: etaRemaining,
      phase: phase ??
          (isDownload ? TransferUiPhase.waiting : TransferUiPhase.preparing),
    );
  }

  void _update(
    String id, {
    String? status,
    double? progress,
    String? detail,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    int? queuePosition,
    int? transferredBytes,
    int? totalBytes,
    Duration? etaRemaining,
    TransferUiPhase? phase,
    TransferFailureReason? failureReason,
  }) {
    final t = _transfers[id];
    if (t == null) return;
    if (t.phase.isTerminal && (phase == null || !phase.isTerminal)) {
      return;
    }
    final effectiveProgress =
        (t.progress >= 1.0 && progress != null && progress < 1.0)
            ? t.progress
            : progress;
    _transfers[id] = t.copyWith(
      status: status,
      progress: effectiveProgress,
      detail: detail,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      queuePosition: queuePosition,
      transferredBytes: transferredBytes,
      totalBytes: totalBytes,
      etaRemaining: etaRemaining,
      phase: phase,
      failureReason: failureReason,
    );
  }

  void _scheduleCleanup(String id) {
    _cleanupTimers[id]?.cancel();
    _transferRuntimeOwners.remove(id);
    unawaited(_runtimeWatchHandles.remove(id)?.cancel() ?? Future.value());
    _cleanupTimers[id] =
        Timer(TransferProgressService.terminalRetentionFor(_transfers[id]?.phase),
            () async {
      _cleanupTimers.remove(id);
      _transferSessionIds.remove(id);
      _transferStartedAt.remove(id);
      _transfers.remove(id);
      if (Zap.isRegistered<NotificationService>()) {
        await Zap.find<NotificationService>().cancelTransferNotification(id);
      }
    });
  }

  void _cancelScheduledCleanup(String id) {
    _cleanupTimers.remove(id)?.cancel();
  }

  void _dismissTransfer(String id) {
    _cancelScheduledCleanup(id);
    _transferSessionIds.remove(id);
    _transferStartedAt.remove(id);
    _transferRuntimeOwners.remove(id);
    unawaited(_runtimeWatchHandles.remove(id)?.cancel() ?? Future.value());
    _transfers.remove(id);
    if (Zap.isRegistered<NotificationService>()) {
      unawaited(Zap.find<NotificationService>().cancelTransferNotification(id));
    }
  }

  void _setActions(String id,
      {String? primaryLabel,
      VoidCallback? primaryAction,
      String? secondaryLabel,
      VoidCallback? secondaryAction,
      TransferActionKind? primaryKind,
      TransferActionKind? secondaryKind}) {
    final t = _transfers[id];
    if (t == null) return;
    final hasPrimary = primaryLabel != null && primaryAction != null;
    final hasSecondary = secondaryLabel != null && secondaryAction != null;
    if (!hasPrimary && !hasSecondary) {
      _transfers[id] = t.copyWith(clearActions: true);
    } else {
      _transfers[id] = t.copyWith(clearActions: true).copyWith(
            actionLabel: primaryLabel,
            action: primaryAction,
            secondaryActionLabel: secondaryLabel,
            secondaryAction: secondaryAction,
            actionKind: primaryKind,
            secondaryActionKind: secondaryKind,
          );
    }
  }

  void _setAction(String id,
      {String? label, VoidCallback? action, TransferActionKind? kind}) {
    _setActions(
      id,
      primaryLabel: label,
      primaryAction: action,
      primaryKind: kind,
    );
  }

  void _setRetryActions(
    Iterable<String> transferIds, {
    required Future<void> Function() onRetry,
    String? label,
  }) {
    final retryLabel = label ?? AppCopy.text('ui8036af59');
    final ids = transferIds.toList(growable: false);
    for (final id in ids) {
      _cancelScheduledCleanup(id);
      _setActions(
        id,
        primaryLabel: retryLabel,
        primaryAction: () {
          for (final retryId in ids) {
            _cancelScheduledCleanup(retryId);
            _setActions(retryId);
          }
          unawaited(onRetry());
        },
        secondaryLabel: AppCopy.text('ui265915f3'),
        secondaryAction: () => _dismissTransfer(id),
      );
    }
  }

  String _newTransferId([int? index]) {
    final base = DateTime.now().microsecondsSinceEpoch;
    _transferSequence = (_transferSequence + 1) % 1000000;
    final suffix = index != null ? '_$index' : '';
    return 'fs_${base}_$_transferSequence$suffix';
  }

  /// Starts hashing in the background as soon as a file is queued. Nothing
  /// waits for it before connecting: sendData either sends it in the metadata
  /// (older peers, awaited there) or streams its own digest into `end` and only
  /// falls back to this one on resume. A value that lands early is recorded so
  /// the metadata can carry it directly.
  void _primeChecksum(_BatchFileDescriptor descriptor) {
    if (descriptor.checksumFuture != null) return;
    final future = TransferChecksum.sha256ForShareableFile(descriptor.file);
    descriptor.checksumFuture = future;
    future.then(
      (checksum) => descriptor.checksumSha256 ??= checksum,
      onError: (Object _) => null,
    );
  }

  Future<String?> _ensureChecksum(_BatchFileDescriptor descriptor) async {
    final existing = descriptor.checksumSha256;
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final checksum = await (descriptor.checksumFuture ??=
        TransferChecksum.sha256ForShareableFile(descriptor.file));
    descriptor.checksumSha256 = checksum;
    return checksum;
  }

  List<_BatchFileDescriptor> _acceptedDescriptorsForRequest(
    TransferRequest request,
    List<_BatchFileDescriptor> descriptors,
  ) {
    final acceptedIds = request.acceptedSenderTransferIds.toSet();
    if (acceptedIds.isEmpty) {
      return descriptors;
    }
    return descriptors
        .where((descriptor) => acceptedIds.contains(descriptor.transferId))
        .toList(growable: false);
  }

  void _watchTransferRuntime({
    required String transferId,
    required String senderUid,
  }) {
    _transferRuntimeOwners[transferId] = senderUid;
    unawaited(
        _runtimeWatchHandles.remove(transferId)?.cancel() ?? Future.value());
    _runtimeWatchHandles[transferId] = _progressService.watchRuntime(
      senderUid: senderUid,
      transferId: transferId,
      onSnapshot: (snapshot) {
        final transfer = _transfers[transferId];
        if (transfer == null || transfer.phase.isTerminal) return;
        final phase = transferRuntimeUiPhase(snapshot);
        final activeLocally = transfer.phase == TransferUiPhase.transferring ||
            transfer.phase == TransferUiPhase.verifying;
        final localBytes = transfer.isDownload || activeLocally;
        final keepLocalPhase = activeLocally && !phase.isTerminal;
        _update(
          transferId,
          progress: localBytes ? null : snapshot.progress,
          status: keepLocalPhase
              ? transfer.status
              : transferRuntimeStatusLabel(snapshot),
          detail: snapshot.failureReason,
          transferredBytes: localBytes ? null : snapshot.bytesTransferred,
          totalBytes: snapshot.totalBytes,
          etaRemaining: localBytes
              ? null
              : snapshot.progress >= 1.0
                  ? Duration.zero
                  : _etaRemainingForProgress(transferId, snapshot.progress),
          phase: keepLocalPhase ? transfer.phase : phase,
        );
        _setLiveCancelAction(transferId);
      },
      onError: (Object error) {
        final transfer = _transfers[transferId];
        if (transfer == null || transfer.phase.isTerminal) {
          return;
        }
        if (error is TimeoutException) {
          final hasActiveTransfer = _transfers.values.any(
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
        _update(
          transferId,
          status: 'Transfer unavailable',
          detail: error.toString(),
          phase: TransferUiPhase.failed,
        );
      },
    );
  }
}
