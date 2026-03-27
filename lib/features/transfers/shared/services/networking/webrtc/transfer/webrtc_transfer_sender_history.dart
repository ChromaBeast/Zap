part of '../webrtc_manager.dart';

extension WebRTCTransferSenderHistory on WebRTCManager {
  Future<void> _writeOutgoingTransferHistory({
    required String? transferId,
    required String name,
    required int size,
    required String? sourcePath,
    required String? sha256,
  }) async {
    try {
      final historyService = Get.find<HistoryService>();
      final historyId = transferId ?? const Uuid().v4();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: name,
        fileSize: size,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
        filePath: d.Value<String?>(sourcePath),
      ));
      if (Get.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = Get.find<TransferHistoryMetadataService>();
        metadata.attachToHistory(
          historyId,
          transferId: transferId,
          sourcePath: sourcePath,
          completedAt: DateTime.now(),
          status: 'completed',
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
            status: 'completed',
          ),
        );
      }
      _logTransferState('send_history_written', transferId: transferId);
    } catch (e) {
      Get.log('Error logging history: $e');
      _logTransferState('send_history_failed', transferId: transferId, data: {
        'error': e.toString(),
      });
    }
  }
}
