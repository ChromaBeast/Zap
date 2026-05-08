part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverControl on WebRTCManager {
  void bindOutgoingTransferToSession({
    required String transferSessionId,
    required String transferId,
    required String fileName,
    required int fileSize,
    String? sourcePath,
    String? relativePath,
    String? sha256,
  }) {
    final session =
        _resolveSessionForTransfer(transferSessionId, activate: true);
    session.outgoingTransferId = transferId;
    session.outgoingFileName = fileName;
    session.outgoingFileSize = fileSize;
    session.outgoingSourcePath = sourcePath;
    session.outgoingRelativePath = relativePath;
    session.outgoingSha256 = sha256;
    session.cancelRequested = false;
    session.cancelActor = null;
    session.cancelReason = null;
    session.cancelTransferId = null;
  }

  void acceptIncomingTransfer({String? transferSessionId}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null || session.incomingFileName == null) return;

    AppResources.log('Accepting incoming transfer');
    _logTransferState('receive_accept_sent',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
          'resumeOffset': session.receivedBytes,
        });

    if (kIsWeb) {
      session.webReceivedChunks.clear();
      session.fileSink = true;
    } else {
      final resolution = await _resolveIncomingReceiveResolution(
        this,
        session: session,
      );
      final file = File(resolution.tempPath);
      await file.parent.create(recursive: true);
      session.incomingTempPath = resolution.tempPath;
      session.fileSink = file.openWrite(
          mode: session.receivedBytes > 0 ? FileMode.append : FileMode.write);
    }

    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!.send(RTCDataChannelMessage(jsonEncode({
        'type': 'accept',
        'offset': session.receivedBytes,
      })));
    }

    _flushBufferedIncomingChunks(transferSessionId: transferSessionId);
    unawaited(_finalizeIncomingTransferIfReady(
      transferSessionId: transferSessionId,
    ));
  }

  void rejectIncomingTransfer({String? transferSessionId}) {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null) return;
    AppResources.log('Rejecting transfer');
    _logTransferState('receive_reject_sent',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
        });
    session.incomingFileName = null;
    session.expectedSize = 0;
    session.fileSink = null;
    session.incomingTempPath = null;
    session.bufferedIncomingChunks.clear();

    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!
          .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
  }
}
