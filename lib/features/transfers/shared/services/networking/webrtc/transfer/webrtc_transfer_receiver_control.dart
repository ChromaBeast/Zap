part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverControl on WebRTCManager {
  bool _rejectInvalidIncomingMetadata(WebRTCTransferSession session) {
    if (session.expectedSize < 0 ||
        session.expectedSize > _maxFileSizeBytes ||
        // Whole-file gzip inflates with no size cap before the checksum
        // runs, and no current sender uses it, so it is refused everywhere.
        session.isCompressed) {
      Zap.log('WebRTC: Rejecting unsupported incoming metadata');
      _logTransferState(
          session.isCompressed
              ? 'receive_rejected_legacy_compression'
              : 'receive_rejected_size_limit',
          transferId: session.incomingTransferId,
          data: {'fileSize': session.expectedSize, 'limit': _maxFileSizeBytes});
      if (session.dataChannel?.state ==
          RTCDataChannelState.RTCDataChannelOpen) {
        session.dataChannel!
            .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
      }
      session.incomingFileName = null;
      session.expectedSize = 0;
      session.bufferedIncomingChunks.clear();
      session.webReceivedChunks.clear();
      session.incomingDigest?.dispose();
      session.incomingDigest = null;
      return true;
    }

    return false;
  }

  /// A cross-account peer always encrypts metadata, so a plaintext one is a
  /// peer trying to skip the app-layer key exchange; refuse it outright.
  bool _rejectUnencryptedIncomingMetadata(
    WebRTCTransferSession session, {
    required String? transferId,
  }) {
    if (!_shouldUseAppLayerEncryption(session)) return false;
    Zap.log('WebRTC: Rejecting unencrypted metadata from another account');
    _logTransferState('receive_rejected_unencrypted', transferId: transferId);
    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!
          .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
    return true;
  }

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

  /// Accepts the file waiting on [transferSessionId]. With [transferId], a
  /// newer file that has since replaced it on that connection is left alone.
  void acceptIncomingTransfer({
    String? transferSessionId,
    String? transferId,
  }) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null || session.incomingFileName == null) return;
    if (transferId != null && session.incomingTransferId != transferId) {
      _logTransferState('receive_accept_stale', transferId: transferId);
      return;
    }

    Zap.log('Accepting incoming transfer');
    _logTransferState('receive_accept_sent',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
          'resumeOffset': session.receivedBytes,
        });

    if (session.fileSink == null) {
      if (kIsWeb) {
        session.webReceivedChunks.clear();
        session.fileSink = true;
      } else {
        final resolution = await _resolveIncomingReceiveResolution(
          this,
          session: session,
        );
        final file = File(resolution.tempPath);
        try {
          await file.parent.create(recursive: true);
          session.fileSink = await file.open(
              mode:
                  session.receivedBytes > 0 ? FileMode.append : FileMode.write);
        } on FileSystemException catch (error) {
          // This method is fire-and-forget; an escaped error would leave the
          // sender waiting for an accept that never comes. Decline instead.
          Zap.log('Incoming temp file unavailable (${error.osError})');
          _logTransferState('receive_temp_open_failed',
              transferId: session.incomingTransferId);
          rejectIncomingTransfer(transferSessionId: transferSessionId);
          return;
        }
        session.incomingTempPath = resolution.tempPath;
      }
    }

    await _offerLanUpgrade(session, transferSessionId: transferSessionId);

    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!.send(RTCDataChannelMessage(jsonEncode({
        'type': 'accept',
        'offset': session.receivedBytes,
      })));
    }

    await _flushBufferedIncomingChunks(transferSessionId: transferSessionId);
    await _finalizeIncomingTransferIfReady(
      transferSessionId: transferSessionId,
    );
  }

  void rejectIncomingTransfer({String? transferSessionId, String? transferId}) {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null) return;
    if (transferId != null && session.incomingTransferId != transferId) {
      _logTransferState('receive_reject_stale', transferId: transferId);
      return;
    }
    Zap.log('Rejecting transfer');
    _logTransferState('receive_reject_sent',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
        });
    // A declined file's plan must not linger for a later file to pick up.
    _registeredReceivePreferences()
        ?.completeTransfer(session.incomingTransferId);
    session.incomingFileName = null;
    session.expectedSize = 0;
    session.fileSink = null;
    session.incomingTempPath = null;
    session.bufferedIncomingChunks.clear();
    session.decryptedWriteBuffer.clear();
    session.webReceivedChunks.clear();
    session.incomingDigest?.dispose();
    session.incomingDigest = null;

    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!
          .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
  }
}
