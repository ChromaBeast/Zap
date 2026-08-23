part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceCompletion on NearbyNativeTransportService {
  Future<void> _completeIncoming(
    _IncomingNearbyMeta meta,
    String savedPath, {
    required String status,
  }) async {
    _putTransfer((_findTransfer(meta.transferId) ??
            ActiveTransfer(
              routeLabel: 'Nearby',
              id: meta.transferId,
              fileName: meta.fileName,
              status: 'Completed',
              progress: 1,
              isDownload: true,
            ))
        .copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: status == 'completed'
          ? 'Saved on this device over nearby native.'
          : 'Skipped because the file already exists.',
    ));
    await _writeHistory(
      transferId: meta.transferId,
      fileName: meta.fileName,
      fileSize: meta.size,
      userOrDeviceName: meta.senderDeviceId ?? 'My Device',
      isSender: false,
      status: status,
      filePath: savedPath,
    );
    if (status == 'completed') {
      await TransportTransferSupport.notifyCompleted(
        transferId: meta.transferId,
        fileName: meta.fileName,
        isDownload: true,
        detail: savedPath,
      );
    } else {
      await TransportTransferSupport.notifySkipped(
        transferId: meta.transferId,
        fileName: meta.fileName,
        isDownload: true,
        detail: savedPath,
      );
    }
  }

  Future<void> _failIncoming(_IncomingNearbyMeta meta, String detail) async {
    _putTransfer((_findTransfer(meta.transferId) ??
            ActiveTransfer(
              routeLabel: 'Nearby',
              id: meta.transferId,
              fileName: meta.fileName,
              status: 'Failed',
              progress: 0,
              isDownload: true,
            ))
        .copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    await _writeHistory(
      transferId: meta.transferId,
      fileName: meta.fileName,
      fileSize: meta.size,
      userOrDeviceName: meta.senderDeviceId ?? 'My Device',
      isSender: false,
      status: 'failed',
    );
    await TransportTransferSupport.notifyFailed(
      transferId: meta.transferId,
      fileName: meta.fileName,
      isDownload: true,
      status: 'Could not save on this device',
      detail: detail,
    );
  }
}

