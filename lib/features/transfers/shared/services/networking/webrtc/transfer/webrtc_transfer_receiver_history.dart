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
      final metadataService = Zap.isRegistered<TransferHistoryMetadataService>()
          ? Zap.find<TransferHistoryMetadataService>()
          : null;
      // Read before anything is awaited: a reset meanwhile empties the session.
      final incomingId = session.incomingTransferId;
      final fileName = session.incomingFileName ?? 'unknown';
      final fileSize = session.expectedSize;
      final senderLabel =
          session.remoteDisplayName ?? session.remoteDeviceId ?? 'Unknown';
      final route = session.activeConnectionRoute;
      final detail = _incomingHistoryDetail(session, status);
      final transferId = incomingId ?? const Uuid().v4();
      final historyId = metadataService == null
          ? transferId
          : await metadataService.historyIdForReceived(transferId);
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: fileName,
        fileSize: fileSize,
        userOrDeviceName: senderLabel,
        isSender: false,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(savedPath),
      ));
      if (metadataService != null) {
        metadataService.attachToHistory(
          historyId,
          transferId: incomingId,
          received: true,
          savedPath: savedPath,
          completedAt: DateTime.now(),
          status: status,
          detail: detail,
          fallback: TransferHistoryMetadata(
            historyId: historyId,
            transferId: incomingId,
            routeType: metadataService.routeTypeForWebRtc(route),
            encrypted: true,
            verificationState: checksumState,
            senderLabel: senderLabel,
            receiverLabel: 'This device',
            savedPath: savedPath,
            completedAt: DateTime.now(),
            status: status,
            detail: detail,
          ),
        );
      }
      if (status == 'completed' && savedPath != null) {
        await HistoryFileActionsService().handleReceived(
          savedPath,
          autoOpen: receivePrefs.autoOpenOnReceive,
        );
      }
      _logTransferState('receive_history_written',
          transferId: incomingId,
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

  String? _incomingHistoryDetail(
    WebRTCTransferSession session,
    String status,
  ) =>
      session.cancelReason ??
      (session.cancelActor != null
          ? 'Cancelled by ${session.cancelActor}.'
          : (status == 'cancelled' ? 'Transfer cancelled.' : null));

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
