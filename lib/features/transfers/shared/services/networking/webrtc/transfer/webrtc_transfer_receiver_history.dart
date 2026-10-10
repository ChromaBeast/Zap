part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverHistory on WebRTCManager {
  Future<void> _recordIncomingTransferHistory({
    required ReceivePreferencesService receivePrefs,
    required String? savedPath,
    required String status,
    required TransferVerificationState checksumState,
    required WebRTCTransferSession session,
  }) async {
    try {
      final historyService = Zap.find<HistoryService>();
      final historyId = session.incomingTransferId ?? const Uuid().v4();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: session.incomingFileName ?? 'unknown',
        fileSize: session.expectedSize,
        userOrDeviceName:
            session.remoteDisplayName ?? session.remoteDeviceId ?? 'Unknown',
        isSender: false,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(savedPath),
      ));
      if (Zap.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = Zap.find<TransferHistoryMetadataService>();
        final detail = session.cancelReason ??
            (session.cancelActor != null
                ? 'Cancelled by ${session.cancelActor}.'
                : (status == 'cancelled' ? 'Transfer cancelled.' : null));
        metadata.attachToHistory(
          historyId,
          transferId: session.incomingTransferId,
          savedPath: savedPath,
          completedAt: DateTime.now(),
          status: status,
          detail: detail,
          fallback: TransferHistoryMetadata(
            historyId: historyId,
            transferId: session.incomingTransferId,
            routeType:
                metadata.routeTypeForWebRtc(session.activeConnectionRoute),
            encrypted: true,
            verificationState: checksumState,
            senderLabel: session.remoteDisplayName ??
                session.remoteDeviceId ??
                'Unknown',
            receiverLabel: 'This device',
            savedPath: savedPath,
            completedAt: DateTime.now(),
            status: status,
            detail: detail,
          ),
        );
      }
      if (status == 'completed' &&
          savedPath != null &&
          receivePrefs.autoOpenOnReceive &&
          Zap.maybeFind<TransferHistoryMetadataService>()
                  ?.metadataForHistory(historyId)
                  ?.contentKind !=
              ShareContentKind.text &&
          Zap.maybeFind<TransferHistoryMetadataService>()
                  ?.metadataForHistory(historyId)
                  ?.contentKind !=
              ShareContentKind.link) {
        await HistoryFileActionsService().openPath(savedPath);
      }
      _logTransferState('receive_history_written',
          transferId: session.incomingTransferId,
          data: {
            'path': savedPath,
            'status': status,
          });
    } catch (e) {
      Zap.log('Error logging history: $e');
      _logTransferState('receive_history_failed',
          transferId: session.incomingTransferId,
          data: {
            'error': e.toString(),
          });
    }
  }

  Future<bool> _verifyIncomingChecksum(
    String filePath, {
    String? expectedSha256,
    String? precomputedSha256,
  }) async {
    if (expectedSha256 == null || expectedSha256.isEmpty) {
      return true;
    }
    // Hashed on arrival when possible; reading the file back is a second full
    // pass over every byte, after the transfer has already been reported done.
    final actualSha256 =
        precomputedSha256 ?? await TransferChecksum.sha256ForFilePath(filePath);
    return actualSha256?.toLowerCase() == expectedSha256.toLowerCase();
  }
}
