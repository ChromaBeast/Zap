part of '../webrtc_manager.dart';

/// Prompts one connection may raise before the user has answered any.
const int _maxUndecidedOffers = 8;

extension WebRTCTransferReceiverControl on WebRTCManager {
  /// While an accepted file is being received, only that same file may
  /// announce itself again (a resume). Anything else would inherit the accept
  /// and be saved under a name and size the user never saw.
  bool _refuseMetadataDuringReceive(
    WebRTCTransferSession session,
    IncomingTransferMetadata metadata,
  ) {
    if (session.fileSink == null && !session.incomingAcceptInProgress) {
      return false;
    }
    final sameFile = metadata.transferId == session.incomingTransferId &&
        metadata.size == session.expectedSize &&
        metadata.relativePath == session.incomingRelativePath &&
        TransferStringUtils.sanitizeFilename(metadata.fileName) ==
            session.incomingFileName;
    // The accept already under way answers a repeat of the same file.
    if (sameFile) return session.incomingAcceptInProgress;
    Zap.log('WebRTC: Refusing a different file during an accepted receive');
    _logTransferState('receive_metadata_refused_busy',
        transferId: metadata.transferId);
    if (session.dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      session.dataChannel!
          .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
    }
    return true;
  }

  /// Ends a connection that keeps raising prompts nobody has answered.
  bool _rejectOfferFlood(
    WebRTCTransferSession session, {
    required String? transferSessionId,
  }) {
    session.undecidedOffers += 1;
    if (session.undecidedOffers <= _maxUndecidedOffers) return false;
    _logTransferState('receive_offer_flood',
        transferId: session.incomingTransferId,
        data: {'undecidedOffers': session.undecidedOffers});
    unawaited(cancelActiveTransfer(
      transferId: session.incomingTransferId,
      transferSessionId: transferSessionId,
      actor: 'receiver',
      reason: 'offer_flood',
    ));
    return true;
  }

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
      // No file is waiting any more, so the idle limit applies again.
      session.incomingTransferId = null;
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

  /// Opens the temp file for the accepted transfer. When it cannot be opened
  /// the transfer is declined and this returns false; also when the connection
  /// was replaced meanwhile, since the accept was not for the new one.
  Future<bool> _openIncomingFile(
    WebRTCTransferSession session, {
    required String? transferSessionId,
  }) async {
    final generation = session.connectionGeneration;
    bool replaced() => session.connectionGeneration != generation;
    session.incomingAcceptInProgress = true;
    try {
      final resolution = await _resolveIncomingReceiveResolution(
        this,
        session: session,
      );
      final file = File(resolution.tempPath);
      await file.parent.create(recursive: true);
      if (replaced()) return false;
      final opened = await file.open(
          mode: session.receivedBytes > 0 ? FileMode.append : FileMode.write);
      if (replaced()) {
        await _closeIncomingSink(opened);
        return false;
      }
      session.fileSink = opened;
      session.incomingTempPath = resolution.tempPath;
      return true;
    } on FileSystemException catch (error) {
      if (replaced()) return false;
      // Accepting is fire-and-forget; an escaped error would leave the
      // sender waiting for an accept that never comes. Decline instead.
      Zap.log('Incoming temp file unavailable (${error.osError})');
      _logTransferState('receive_temp_open_failed',
          transferId: session.incomingTransferId);
      rejectIncomingTransfer(transferSessionId: transferSessionId);
      return false;
    } finally {
      if (!replaced()) session.incomingAcceptInProgress = false;
    }
  }

  /// Whether the file waiting on [transferSessionId] is still the one with
  /// these details (what the user was asked about). A newer offer may have
  /// replaced it, also under the same id. Pass [relativePath] as an empty
  /// string when the user was shown no folder.
  bool isIncomingOfferCurrent({
    String? transferSessionId,
    String? transferId,
    String? fileName,
    int? size,
    String? relativePath,
  }) {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null || session.incomingFileName == null) return false;
    return (transferId == null || session.incomingTransferId == transferId) &&
        (fileName == null || session.incomingFileName == fileName) &&
        (size == null || session.expectedSize == size) &&
        (relativePath == null ||
            TransferStringUtils.sameFolder(
                session.incomingRelativePath, relativePath));
  }

  /// Accepts the file waiting on [transferSessionId], unless it is no longer
  /// the one described; see [isIncomingOfferCurrent].
  void acceptIncomingTransfer({
    String? transferSessionId,
    String? transferId,
    String? fileName,
    int? size,
    String? relativePath,
  }) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null || session.incomingFileName == null) return;
    if (!isIncomingOfferCurrent(
      transferSessionId: transferSessionId,
      transferId: transferId,
      fileName: fileName,
      size: size,
      relativePath: relativePath,
    )) {
      _logTransferState('receive_accept_stale', transferId: transferId);
      return;
    }
    if (session.incomingAcceptInProgress) return;
    session.undecidedOffers = 0;
    final generation = session.connectionGeneration;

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
      } else if (!await _openIncomingFile(
        session,
        transferSessionId: transferSessionId,
      )) {
        return;
      }
    }
    _stageIncomingContentKind(session);

    await _offerLanUpgrade(session, transferSessionId: transferSessionId);
    if (session.connectionGeneration != generation) return;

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
    session.undecidedOffers = 0;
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
