part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceTransfers on LanDirectTransportService {
  Future<void> _sendFileBytesPipelined({
    required Socket socket,
    required String filePath,
    required int fileSize,
    required int offset,
    required String transferId,
    required String fileName,
    required DateTime startedAt,
  }) async {
    final file = File(filePath);
    final reader = await file.open();
    var chunkSize = LanDirectTransportService._defaultChunkSize;
    var sent = offset;
    var inFlightChunks = 0;

    try {
      await reader.setPosition(offset);
      while (sent < fileSize) {
        final remaining = fileSize - sent;
        final readSize = remaining < chunkSize ? remaining : chunkSize;
        final chunk = await reader.read(readSize);
        if (chunk.isEmpty) {
          throw StateError('File ended before all bytes were sent.');
        }

        socket.add(chunk);
        sent += chunk.length;
        inFlightChunks += 1;

        if (inFlightChunks >= LanDirectTransportService._slidingWindowChunks) {
          await socket.flush();
          inFlightChunks = 0;
        }

        final snapshot = await _updateProgress(
          transferId: transferId,
          fileName: fileName,
          isDownload: false,
          bytesDone: sent,
          bytesTotal: fileSize,
          startedAt: startedAt,
        );
        if (snapshot.currentSpeedBps >
            LanDirectTransportService._throughputUpgradeThresholdBps) {
          chunkSize = LanDirectTransportService._fastChunkSize;
        }
      }

      if (inFlightChunks > 0) {
        await socket.flush();
      }
    } finally {
      await reader.close();
    }
  }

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
                id: transferId,
                fileName: fileName,
                status: isDownload
                    ? 'Receiving over local network...'
                    : 'Sending over local network...',
                progress: progress,
                isDownload: isDownload,
                phase: TransferUiPhase.transferring,
              ))
          .copyWith(
        status: isDownload
            ? 'Receiving over local network...'
            : 'Sending over local network...',
        progress: progressClamped,
        phase: TransferUiPhase.transferring,
        detail: 'Route: LAN socket | $speedLabel',
        etaRemaining: eta,
        currentSpeedBps: snapshot.currentSpeedBps,
        averageSpeedBps: snapshot.averageSpeedBps,
        transferredBytes: bytesDone,
        totalBytes: bytesTotal,
      ),
    );
    await TransportTransferSupport.notifyProgress(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: notificationProgress,
      detail:
          'Route: LAN socket | $speedLabel | ${TransferProgressFormatting.eta(snapshot.estimatedSecondsRemaining)}',
    );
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
      status:
          isDownload ? 'Receiving on this device...' : 'Starting transfer...',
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
    _putTransfer(_find(transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: file.name,
      fileSize: file.size,
      userOrDeviceName: targetLabel,
      isSender: true,
      status: 'failed',
      filePath: file.path,
    );
    await TransportTransferSupport.notifyFailed(
      transferId: transferId,
      fileName: file.name,
      isDownload: false,
      status: 'LAN transfer failed',
      detail: detail,
    );
  }

  Future<void> _completeReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String savedPath,
    required String status,
  }) async {
    _putTransfer(_find(transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: status == 'completed'
          ? 'Saved on this device over LAN.'
          : 'Skipped because the file already exists.',
    ));
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: 'My Device',
      isSender: false,
      status: status,
      filePath: savedPath,
    );
    if (status == 'completed') {
      await TransportTransferSupport.notifyCompleted(
        transferId: transferId,
        fileName: fileName,
        isDownload: true,
        detail: savedPath,
      );
    } else {
      await TransportTransferSupport.notifySkipped(
        transferId: transferId,
        fileName: fileName,
        isDownload: true,
        detail: savedPath,
      );
    }
    if (status == 'completed' &&
        Zap.find<ReceivePreferencesService>().autoOpenOnReceive) {
      await HistoryFileActionsService().openPath(savedPath);
    }
  }

  Future<void> _failReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String detail,
  }) async {
    _putTransfer(_find(transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: 'My Device',
      isSender: false,
      status: 'failed',
    );
    await TransportTransferSupport.notifyFailed(
      transferId: transferId,
      fileName: fileName,
      isDownload: true,
      status: 'Could not save on this device',
      detail: detail,
    );
  }

  Future<void> _writeHistory({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    required String status,
    String? filePath,
  }) async {
    await TransportTransferSupport.writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: userOrDeviceName,
      isSender: isSender,
      status: status,
      filePath: filePath,
    );
  }

  ActiveTransfer? _find(String id) =>
      TransportTransferSupport.findTransfer(activeTransfers, id);

  void _putTransfer(ActiveTransfer transfer) {
    TransportTransferSupport.upsertTransfer(activeTransfers, transfer);
  }
}
