part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceTransferUpdates
    on NearbyNativeTransportService {
  Future<void> _updateTransferProgress({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required int bytesDone,
    required int totalBytes,
  }) async {
    final progress = totalBytes <= 0 ? 0.0 : bytesDone / totalBytes;
    final progressClamped = progress.clamp(0.0, 1.0);
    final notificationProgress = progress.clamp(0.0, 0.99);
    _putTransfer(
      (_findTransfer(transferId) ??
              ActiveTransfer(
                routeLabel: 'Nearby',
                id: transferId,
                fileName: fileName,
                status: isDownload
                    ? 'Receiving nearby transfer…'
                    : 'Sending nearby transfer…',
                progress: progress,
                isDownload: isDownload,
                phase: TransferUiPhase.transferring,
              ))
          .copyWith(
        status: isDownload
            ? 'Receiving nearby transfer…'
            : 'Sending nearby transfer…',
        progress: progressClamped,
        transferredBytes: bytesDone,
        totalBytes: totalBytes,
        phase: TransferUiPhase.transferring,
        detail: AppCopy.text('ui9dadb872'),
      ),
    );
    await TransportTransferSupport.notifyProgress(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      progress: notificationProgress,
      detail: AppCopy.text('ui9dadb872'),
    );
  }

  Future<void> _notifyStart({
    required String transferId,
    required String fileName,
    required bool isDownload,
    required String detail,
  }) async {
    await TransportTransferSupport.notifyStarted(
      transferId: transferId,
      fileName: fileName,
      isDownload: isDownload,
      status: isDownload
          ? 'Receiving nearby transfer…'
          : 'Sending nearby transfer…',
      detail: detail,
    );
  }

  Future<void> _completeOutgoing(
    _OutgoingNearbyTransfer outgoing, {
    required String status,
    required String detail,
  }) async {
    _putTransfer(_findTransfer(outgoing.transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: outgoing.transferId,
      fileName: outgoing.file.name,
      fileSize: outgoing.file.size,
      userOrDeviceName: outgoing.targetLabel,
      isSender: true,
      status: status,
      filePath: outgoing.file.path,
    );
    if (status == 'completed') {
      await TransportTransferSupport.notifyCompleted(
        transferId: outgoing.transferId,
        fileName: outgoing.file.name,
        isDownload: false,
        detail: detail,
      );
    } else {
      await TransportTransferSupport.notifySkipped(
        transferId: outgoing.transferId,
        fileName: outgoing.file.name,
        isDownload: false,
        detail: detail,
      );
    }
  }

  Future<void> _failOutgoing(
    _OutgoingNearbyTransfer outgoing,
    String detail,
  ) async {
    _putTransfer(_findTransfer(outgoing.transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: outgoing.transferId,
      fileName: outgoing.file.name,
      fileSize: outgoing.file.size,
      userOrDeviceName: outgoing.targetLabel,
      isSender: true,
      status: 'failed',
      filePath: outgoing.file.path,
    );
    await TransportTransferSupport.notifyFailed(
      transferId: outgoing.transferId,
      fileName: outgoing.file.name,
      isDownload: false,
      status: 'Nearby native transfer failed',
      detail: detail,
    );
  }
}
