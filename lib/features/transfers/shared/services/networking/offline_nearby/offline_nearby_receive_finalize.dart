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
    final (path: savedPath, :saved) =
        await _finalizeIncomingUpload(accepted, file, resolution);
    if (accepted.secureSession.isTransferCancelled(transferId)) {
      await _handleNearbyCancelledReceive(
        requestId: requestId,
        transferId: transferId,
        accepted: accepted,
        file: file,
        resolution: resolution,
        // A cancel must never delete a file that was there before.
        savedPath: saved ? savedPath : null,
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
      verificationState: resolution.expectedSha256 == null
          ? TransferVerificationState.none
          : TransferVerificationState.verified,
    );
    _updateTransfer(transferId, status: 'Completed', progress: 1.0);
    _scheduleTransferCleanup(transferId);
    Zap.find<ReceivePreferencesService>().completeTransfer(transferId);
    if (saved) {
      final receivePrefs = Zap.find<ReceivePreferencesService>();
      await HistoryFileActionsService().handleReceived(
        savedPath,
        autoOpen: receivePrefs.autoOpenOnReceive,
      );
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
      await _deleteIfPresent(finalFile);
    }
    await _deleteIfPresent(tempFile);
    _markNearbyTransferCancelled(transferId);
    _markNearbyTransferUiCancelled(
      transferId,
      detail: AppCopy.text('ui3b79aa8'),
    );
    Zap.find<ReceivePreferencesService>().completeTransfer(transferId);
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
