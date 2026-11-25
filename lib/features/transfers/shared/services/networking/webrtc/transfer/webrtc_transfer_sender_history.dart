part of '../webrtc_manager.dart';

extension WebRTCTransferSenderHistory on WebRTCManager {
  String _historyStatusForFinalization(
      WebRTCTransferFinalization finalization) {
    if (finalization.isCancelled) return TransferOutcome.cancelled.token;
    if (finalization.isSkipped) return TransferOutcome.skipped.token;
    return finalization.isFailed
        ? TransferOutcome.failed.token
        : TransferOutcome.completed.token;
  }

  Future<void> _writeOutgoingTransferHistory({
    required String? transferId,
    required String name,
    required int size,
    required String? sourcePath,
    required String? sha256,
    required WebRTCTransferFinalization finalization,
  }) async {
    try {
      final historyService = Zap.find<HistoryService>();
      final historyId = transferId ?? const Uuid().v4();
      final historyStatus = _historyStatusForFinalization(finalization);
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: name,
        fileSize: size,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: true,
        timestamp: DateTime.now(),
        status: historyStatus,
        filePath: d.Value<String?>(sourcePath),
      ));
      if (Zap.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = Zap.find<TransferHistoryMetadataService>();
        metadata.attachToHistory(
          historyId,
          transferId: transferId,
          sourcePath: sourcePath,
          completedAt: DateTime.now(),
          status: finalization.status,
          detail: finalization.detail,
          fallback: TransferHistoryMetadata(
            historyId: historyId,
            transferId: transferId,
            routeType: metadata.routeTypeForWebRtc(currentConnectionRoute),
            encrypted: true,
            verificationState: sha256 == null || sha256.isEmpty
                ? TransferVerificationState.none
                : TransferVerificationState.skipped,
            receiverLabel: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
            sourcePath: sourcePath,
            completedAt: DateTime.now(),
            status: finalization.status,
            detail: finalization.detail,
          ),
        );
      }
      _logTransferState('send_history_written', transferId: transferId, data: {
        'status': historyStatus,
        'finalizationStatus': finalization.status,
        if (finalization.actor != null) 'actor': finalization.actor,
        if (finalization.reason != null) 'reason': finalization.reason,
      });
    } catch (e) {
      Zap.log('Error logging history: $e');
      _logTransferState('send_history_failed', transferId: transferId, data: {
        'error': e.toString(),
      });
    }
  }
}
