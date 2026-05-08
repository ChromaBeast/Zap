part of 'offline_nearby_service.dart';

extension OfflineNearbyReceiveFinalize on OfflineNearbyService {
  Future<String?> _completeIncomingUpload(
    String requestId,
    String transferId,
    _OfflineNearbyAcceptedRequest accepted,
    _OfflineNearbyRequestFile file,
    _OfflineNearbyReceiveResolution resolution,
  ) async {
    if (accepted.secureSession.isTransferCancelled(transferId)) {
      await _handleNearbyCancelledReceive(
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution: resolution,
      );
      return null;
    }
    final savedPath = await _finalizeIncomingUpload(accepted, file, resolution);
    if (accepted.secureSession.isTransferCancelled(transferId)) {
      await _handleNearbyCancelledReceive(
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution: resolution,
        savedPath: savedPath,
      );
      return null;
    }
    await _logHistory(
      historyId: transferId,
      transferId: transferId,
      fileName: file.fileName,
      fileSize: file.fileSize,
      userOrDeviceName: accepted.senderLabel,
      isSender: false,
      status: 'completed',
      filePath: savedPath,
      verificationState: file.sha256 == null
          ? TransferVerificationState.none
          : TransferVerificationState.verified,
    );
    _updateTransfer(transferId, status: 'Completed', progress: 1.0);
    _scheduleTransferCleanup(transferId);
    AppResources.find<ReceivePreferencesService>().completeTransfer(transferId);
    final receivePrefs = AppResources.find<ReceivePreferencesService>();
    if (receivePrefs.autoOpenOnReceive) {
      await HistoryFileActionsService().openPath(savedPath);
    }
    accepted.completeTransfer(transferId);
    if (accepted.isEmpty) {
      _acceptedRequests.remove(requestId);
      _secureSessions.remove(requestId);
    }
    return savedPath;
  }

  Future<void> _handleNearbyCancelledReceive({
    required String requestId,
    required String transferId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
    required _OfflineNearbyReceiveResolution resolution,
    String? savedPath,
  }) async {
    final tempFile = File(resolution.tempPath);
    if (savedPath != null && savedPath.isNotEmpty) {
      final finalFile = File(savedPath);
      if (await finalFile.exists()) {
        await finalFile.delete();
      }
    }
    if (await tempFile.exists()) {
      await tempFile.delete();
    }
    _markNearbyTransferCancelled(transferId);
    _markNearbyTransferUiCancelled(
      transferId,
      detail: 'Cancelled by receiver.',
    );
    AppResources.find<ReceivePreferencesService>().completeTransfer(transferId);
    accepted.completeTransfer(transferId);
    if (accepted.isEmpty) {
      _acceptedRequests.remove(requestId);
      _secureSessions.remove(requestId);
    }
    await _logNearbyCancellationOnce(
      transferId: transferId,
      fileName: file.fileName,
      fileSize: file.fileSize,
      userOrDeviceName: accepted.senderLabel,
      isSender: false,
    );
    _scheduleTransferCleanup(transferId);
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
      historyId: transferId,
      transferId: transferId,
      fileName: file.fileName,
      fileSize: file.fileSize,
      userOrDeviceName: accepted.senderLabel,
      isSender: false,
      status: 'failed',
    );
  }
}
