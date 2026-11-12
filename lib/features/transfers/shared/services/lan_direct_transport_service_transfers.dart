part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceTransfers on LanDirectTransportService {
  Future<TransferProgressSnapshot> _updateProgress({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required int bytesDone,
    required int bytesTotal,
    required DateTime startedAt,
  }) async {
    final progress = bytesTotal == 0 ? 0.0 : bytesDone / bytesTotal;
    final progressClamped = progress.clamp(0.0, 1.0);
    final notificationProgress = progress.clamp(0.0, 0.99);
    final sampler = _progressSamplers.putIfAbsent(
      transferId,
      TransferProgressWindowSampler.new,
    );
    final snapshot = sampler.record(
      transferredBytes: bytesDone,
      totalBytes: bytesTotal,
    );
    if (Zap.isRegistered<TransferProgressService>()) {
      Zap.find<TransferProgressService>().recordProgressSnapshot(
        transferId: transferId,
        transferredBytes: bytesDone,
        totalBytes: bytesTotal,
      );
    }
    final speedLabel = TransferProgressFormatting.speed(
      snapshot.currentSpeedBps > 0
          ? snapshot.currentSpeedBps
          : snapshot.averageSpeedBps,
    );
    final eta = Duration(seconds: snapshot.estimatedSecondsRemaining);
    _putTransfer(
      (_find(transferId) ??
              ActiveTransfer(
                routeLabel: 'LAN Direct',
                id: transferId,
                fileName: fileName,
                status: isDownload
                    ? 'Receiving over local network…'
                    : 'Sending over local network…',
                progress: progress,
                isDownload: isDownload,
                phase: TransferUiPhase.transferring,
              ))
          .copyWith(
        status: isDownload
            ? 'Receiving over local network…'
            : 'Sending over local network…',
        progress: progressClamped,
        phase: TransferUiPhase.transferring,
        detail: AppCopy.text('ui927195cc', [(speedLabel).toString()]),
        etaRemaining: eta,
        currentSpeedBps: snapshot.currentSpeedBps,
        averageSpeedBps: snapshot.averageSpeedBps,
        transferredBytes: bytesDone,
        totalBytes: bytesTotal,
      ),
    );
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    final lastNotify = _lastNotificationMs[transferId] ?? 0;
    if (bytesDone >= bytesTotal || nowMs - lastNotify >= 1000) {
      _lastNotificationMs[transferId] = nowMs;
      unawaited(TransportTransferSupport.notifyProgress(
        transferId: transferId,
        fileName: fileName,
        isDownload: isDownload,
        progress: notificationProgress,
        detail: AppCopy.text('uif0a4409', [
          (speedLabel).toString(),
          (TransferProgressFormatting.eta(snapshot.estimatedSecondsRemaining))
              .toString()
        ]),
      ));
    }
    return snapshot;
  }

  Future<void> _notifyStart(
    String transferId,
    String fileName,
    bool isDownload,
    String detail,
  ) async {
    await TransportTransferSupport.notifyStarted(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      status: isDownload ? 'Receiving on this device…' : 'Starting transfer…',
      detail: detail,
    );
  }

  Future<void> _completeSend({
    required String transferId,
    required ShareableFile file,
    required String targetLabel,
    required String status,
    required String detail,
  }) async {
    _lastNotificationMs.remove(transferId);
    _putTransfer(_find(transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: detail,
    ));
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: file.name,
      fileSize: file.size,
      userOrDeviceName: targetLabel,
      isSender: true,
      status: status,
      filePath: file.path,
    );
    if (status == 'completed') {
      await TransportTransferSupport.notifyCompleted(
        transferId: transferId,
        fileName: file.name,
        isDownload: false,
        detail: detail,
      );
    } else {
      await TransportTransferSupport.notifySkipped(
        transferId: transferId,
        fileName: file.name,
        isDownload: false,
        detail: detail,
      );
    }
  }

  Future<void> _failSend({
    required String transferId,
    required ShareableFile file,
    required String targetLabel,
    required String detail,
  }) async {
    _lastNotificationMs.remove(transferId);
    _progressSamplers.remove(transferId);
    final cancelled = _cancelledTransferIds.remove(transferId);
    if (!cancelled) {
      _putTransfer(_find(transferId)!.copyWith(
        status: 'Failed',
        phase: TransferUiPhase.failed,
        detail: detail,
      ));
    }
    await _writeHistory(
      transferId: transferId,
      fileName: file.name,
      fileSize: file.size,
      userOrDeviceName: targetLabel,
      isSender: true,
      status: cancelled ? 'cancelled' : 'failed',
      filePath: file.path,
    );
    if (cancelled) return;
    await TransportTransferSupport.notifyFailed(
      transferId: transferId,
      fileName: file.name,
      isDownload: false,
      status: 'LAN transfer failed',
      detail: detail,
    );
  }
}
