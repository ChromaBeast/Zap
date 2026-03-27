part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverHistory on WebRTCManager {
  Future<void> _recordIncomingTransferHistory({
    required ReceivePreferencesService receivePrefs,
    required String? savedPath,
    required String status,
    required TransferVerificationState checksumState,
  }) async {
    try {
      final historyService = Get.find<HistoryService>();
      final historyId = _incomingTransferId ?? const Uuid().v4();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: _incomingFileName ?? 'unknown',
        fileSize: _expectedSize,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: false,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(savedPath),
      ));
      if (Get.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = Get.find<TransferHistoryMetadataService>();
        metadata.attachToHistory(
          historyId,
          transferId: _incomingTransferId,
          savedPath: savedPath,
          completedAt: DateTime.now(),
          status: status,
          fallback: TransferHistoryMetadata(
            historyId: historyId,
            transferId: _incomingTransferId,
            routeType: metadata.routeTypeForWebRtc(currentConnectionRoute),
            encrypted: true,
            verificationState: checksumState,
            senderLabel: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
            receiverLabel: 'This device',
            savedPath: savedPath,
            completedAt: DateTime.now(),
            status: status,
          ),
        );
      }
      if (status == 'completed' &&
          savedPath != null &&
          receivePrefs.autoOpenOnReceive) {
        await HistoryFileActionsService().openPath(savedPath);
      }
      _logTransferState('receive_history_written',
          transferId: _incomingTransferId,
          data: {
            'path': savedPath,
            'status': status,
          });
    } catch (e) {
      Get.log('Error logging history: $e');
      _logTransferState('receive_history_failed',
          transferId: _incomingTransferId,
          data: {
            'error': e.toString(),
          });
    }
  }

  Future<bool> _verifyIncomingChecksum(
    String filePath, {
    String? expectedSha256,
  }) async {
    if (expectedSha256 == null || expectedSha256.isEmpty) {
      return true;
    }
    final actualSha256 = await TransferChecksum.sha256ForFilePath(filePath);
    return actualSha256 == expectedSha256;
  }
}
