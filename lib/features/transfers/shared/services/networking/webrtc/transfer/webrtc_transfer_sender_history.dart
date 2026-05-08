part of '../webrtc_manager.dart';

extension WebRTCTransferSenderHistory on WebRTCManager {
  String _historyStatusForFinalization(
      WebRTCTransferFinalization finalization) {
    if (finalization.isCancelled) return 'cancelled';
    return finalization.isFailed ? 'failed' : 'completed';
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
      final historyService = AppResources.find<HistoryService>();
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
      if (AppResources.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = AppResources.find<TransferHistoryMetadataService>();
        metadata.attachToHistory(
          historyId,
          transferId: transferId,
          sourcePath: sourcePath,
          completedAt: DateTime.now(),
          status: finalization.status,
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
      AppResources.log('Error logging history: $e');
      _logTransferState('send_history_failed', transferId: transferId, data: {
        'error': e.toString(),
      });
    }
  }
}
