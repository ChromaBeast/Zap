part of 'offline_nearby_service.dart';

extension OfflineNearbyReceiveFinalize on OfflineNearbyService {
  Future<String> _completeIncomingUpload(
    String requestId,
    String transferId,
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
    _OfflineNearbyReceiveResolution resolution,
  ) async {
    final savedPath = await _finalizeIncomingUpload(accepted, file, resolution);
    await _logHistory(
      fileName: file.fileName,
      fileSize: file.fileSize,
      userOrDeviceName: accepted.senderLabel,
      isSender: false,
      status: 'completed',
      filePath: savedPath,
    );
    _updateTransfer(transferId, status: 'Completed', progress: 1.0);
    _scheduleTransferCleanup(transferId);
    Get.find<ReceivePreferencesService>().completeTransfer(transferId);
    accepted.completeTransfer(transferId);
    if (accepted.isEmpty) {
      _acceptedRequests.remove(requestId);
      _secureSessions.remove(requestId);
    }
    return savedPath;
  }

  Future<void> _failIncomingUpload(
    String transferId,
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
    Object error,
  ) async {
    _updateTransfer(
      transferId,
      status: 'Failed (receive)',
      detail: error.toString().split('\n').first,
    );
    await _logHistory(
      fileName: file.fileName,
      fileSize: file.fileSize,
      userOrDeviceName: accepted.senderLabel,
      isSender: false,
      status: 'failed',
    );
  }
}
