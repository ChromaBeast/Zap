part of '../webrtc_manager.dart';

extension WebRTCTransferReceiver on WebRTCManager {
  Future<void> _handleIncomingMetadata(IncomingTransferMetadata metadata,
      {String? transferSessionId}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null) return;
    if (_sessionCancelMatches(session, transferId: metadata.transferId)) {
      _logTransferState('receive_metadata_ignored_cancelled',
          transferId: metadata.transferId);
      return;
    }
    if (_refuseMetadataDuringReceive(session, metadata)) return;
    session.cancelRequested = false;
    session.cancelActor = null;
    session.cancelReason = null;
    session.cancelTransferId = null;
    session.incomingFileName =
        TransferStringUtils.sanitizeFilename(metadata.fileName);
    session.incomingRelativePath = metadata.relativePath;
    session.incomingContentKind = metadata.contentKind;
    session.incomingSha256 = metadata.sha256;
    session.incomingHashInEnd = metadata.hashInEnd;
    if (_rejectUnsupportedStreamCompression(session, metadata)) return;
    session.expectedSize = metadata.size;
    session.incomingTransferId = metadata.transferId;
    session.isCompressed = metadata.compressed;
    session.receivedBytes = 0;
    session.incomingChunkIndex = 0;
    session.endSignalPending = false;
    _logTransferState('receive_metadata',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
          'fileSize': session.expectedSize,
          'compressed': session.isCompressed
        });

    if (_rejectInvalidIncomingMetadata(session)) return;

    final generation = session.connectionGeneration;
    final (partialSize: partialSize, expectedSha256: expectedSha256) =
        await _resolveIncomingResume(session);
    if (session.connectionGeneration != generation) return;
    session.receivedBytes = partialSize;
    _startIncomingDigest(
      session,
      expectedSha256: expectedSha256,
      resumeOffset: partialSize,
    );
    _announceResumeIfPartial(session);
    Zap.log(
      'Incoming file metadata received '
      '(compressed: ${session.isCompressed})',
    );
    // Only a file the user already approved, from that sender, with that id,
    // name and size, goes through unasked; anything else gets the prompt.
    if (session.fileSink != null ||
        _incomingApprovals.take(
          senderUid: session.remoteUserId,
          transferId: session.incomingTransferId,
          fileName: session.incomingFileName ?? '',
          size: session.expectedSize,
        )) {
      Zap.log('Auto-accepting/resuming already accepted transfer');
      _logTransferState('receive_auto_accept_resume',
          transferId: session.incomingTransferId);
      acceptIncomingTransfer(transferSessionId: transferSessionId);
      return;
    }
    if (_rejectOfferFlood(session, transferSessionId: transferSessionId)) {
      return;
    }
    _notifyIncomingRequest(session);
    _dispatchIncomingRequestFor(
      session,
      metadata,
      transferSessionId: transferSessionId,
    );
  }

  /// Remembers a short text or link for history once it has been accepted. An
  /// offer nobody accepted leaves nothing behind.
  void _stageIncomingContentKind(WebRTCTransferSession session) {
    final transferId = session.incomingTransferId;
    if (transferId == null || session.expectedSize > 65536) return;
    Zap.maybeFind<TransferHistoryMetadataService>()
        ?.stageReceivedContentKind(transferId, session.incomingContentKind);
  }

  /// How much of the file a partial temp file already holds, and the checksum
  /// to expect. The resolution is the authority on the expected checksum: it
  /// may come from a planned batch entry rather than from the metadata.
  Future<({int partialSize, String? expectedSha256})> _resolveIncomingResume(
    WebRTCTransferSession session,
  ) async {
    int partialSize = 0;
    String? expectedSha256 = session.incomingSha256;
    if (kIsWeb) {
      expectedSha256 = _expectedBrowserChecksum(session);
      session.incomingSha256 = expectedSha256;
    }
    if (!kIsWeb) {
      try {
        final resolution = await _resolveIncomingReceiveResolution(
          this,
          session: session,
        );
        expectedSha256 = resolution.expectedSha256;
        final file = File(resolution.tempPath);
        if (await file.exists()) {
          partialSize = await file.length();
          if (partialSize > session.expectedSize ||
              partialSize == session.expectedSize) {
            partialSize = 0;
          }
        }
      } catch (e) {
        partialSize = 0;
      }
    }
    return (partialSize: partialSize, expectedSha256: expectedSha256);
  }

  void _announceResumeIfPartial(WebRTCTransferSession session) {
    if (session.receivedBytes > 0 &&
        session.expectedSize > 0 &&
        session.incomingTransferId != null) {
      for (final listener in List.of(_resumeListeners)) {
        listener(
          session.incomingTransferId!,
          session.receivedBytes,
          session.expectedSize,
        );
      }
      Zap.log(
          'WebRTC: Resuming transfer at ${session.receivedBytes} / ${session.expectedSize} bytes');
      _logTransferState('receive_resume_detected',
          transferId: session.incomingTransferId,
          data: {
            'receivedBytes': session.receivedBytes,
            'expectedBytes': session.expectedSize
          });
    }
  }

  void _notifyIncomingRequest(WebRTCTransferSession session) {
    try {
      if (Zap.isRegistered<NotificationService>()) {
        final notificationService = Zap.find<NotificationService>();
        final transferId = session.incomingTransferId;
        if (transferId != null && session.incomingFileName != null) {
          notificationService.showTransferStartedNotification(
            transferId: transferId,
            fileName: session.incomingFileName!,
            isDownload: true,
            status: 'Incoming file request',
            detail: AppCopy.text('uibecb56cc'),
            stage: TransferNotificationStage.request,
          );
        } else {
          notificationService.showTransferNotification(
            title: AppCopy.text('ui8061cac0'),
            body: AppCopy.text('uia20e7220'),
            detail: AppCopy.text('ui66888157',
                [(session.incomingFileName ?? 'A file').toString()]),
            stage: TransferNotificationStage.request,
          );
        }
      }
    } catch (e) {
      Zap.log('Error showing local notification: $e');
      _logTransferState('receive_notification_failed',
          transferId: session.incomingTransferId,
          data: {'error': e.toString()});
    }
  }

  void _dispatchIncomingRequestFor(
    WebRTCTransferSession session,
    IncomingTransferMetadata metadata, {
    required String? transferSessionId,
  }) {
    if (session.incomingTransferId != null) {
      final request = IncomingTransferRequest(
          fileName: session.incomingFileName ?? '',
          deviceId: session.remoteDeviceId ?? 'Unknown',
          size: session.expectedSize,
          transferId: session.incomingTransferId!,
          remoteUserId: session.remoteUserId,
          relativePath: metadata.relativePath,
          sha256: metadata.sha256,
          transferSessionId: transferSessionId ?? _activeTransferSessionId);
      if (!_dispatchIncomingRequest(request)) {
        Zap.log('WebRTC: No listener for incoming request, buffering...');
        session.bufferedIncomingRequest = request;
        _logTransferState('receive_request_buffered',
            transferId: session.incomingTransferId);
      } else {
        _logTransferState('receive_request_dispatched',
            transferId: session.incomingTransferId);
      }
    }
  }

  /// Stores bytes of the original file; see `_handleIncomingChunk`, which
  /// inflates streamed-gzip frames before they get here.
  Future<void> _storeIncomingChunk(Uint8List chunk,
      {String? transferSessionId, bool finalizeIfReady = true}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null ||
        session.fileSink == null ||
        _sessionCancelMatches(
          session,
          transferId: session.incomingTransferId,
        )) {
      return;
    }
    // Bound every platform, not just web: an oversized stream would otherwise
    // be written to disk before finalize notices the size mismatch.
    if (session.receivedBytes + chunk.length > session.expectedSize) {
      throw StateError('Received more bytes than declared by the sender.');
    }
    if (kIsWeb) {
      session.webReceivedChunks.add(chunk);
    } else {
      session.decryptedWriteBuffer.add(chunk);
      if (session.decryptedWriteBuffer.length >= 1024 * 1024) {
        // 1 MB buffer
        await _flushDecryptedBuffer(session);
      }
    }
    // Fed here rather than from the write buffer so the digest sees exactly the
    // bytes that were accepted, in file order, including replayed pre-sink ones.
    session.incomingDigest?.add(chunk);
    session.receivedBytes += chunk.length;
    if (session.expectedSize > 0 && session.incomingTransferId != null) {
      final progress = session.receivedBytes / session.expectedSize;
      final isDone = session.receivedBytes >= session.expectedSize;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      // Throttle listener calls to ~100 ms to avoid per-chunk RTDB/notification
      // work on the receiver side. Completion always fires.
      final shouldNotify =
          isDone || nowMs - (session.lastProgressNotifyMs ?? 0) >= 100;
      if (shouldNotify) {
        session.lastProgressNotifyMs = nowMs;
        for (final listener in List.of(_progressListeners)) {
          listener(session.incomingTransferId!, progress);
        }
      }
      if (session.receivedBytes == session.expectedSize ||
          session.receivedBytes == chunk.length ||
          progress >= 0.25 &&
              (session.receivedBytes - chunk.length) / session.expectedSize <
                  0.25 ||
          progress >= 0.50 &&
              (session.receivedBytes - chunk.length) / session.expectedSize <
                  0.50 ||
          progress >= 0.75 &&
              (session.receivedBytes - chunk.length) / session.expectedSize <
                  0.75) {
        _logTransferState('receive_progress',
            transferId: session.incomingTransferId,
            data: {
              'receivedBytes': session.receivedBytes,
              'expectedBytes': session.expectedSize
            });
      }
    }
    if (finalizeIfReady &&
        session.endSignalPending &&
        session.receivedBytes >= session.expectedSize) {
      await _finalizeIncomingTransferIfReady(
          transferSessionId: transferSessionId);
    }
  }

  Future<void> _flushBufferedIncomingChunks({String? transferSessionId}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null || session.bufferedIncomingChunks.isEmpty) return;
    final bufferedChunks = List<Uint8List>.from(session.bufferedIncomingChunks);
    session.bufferedIncomingChunks.clear();
    _logTransferState('receive_buffered_chunks_flushed',
        transferId: session.incomingTransferId,
        data: {'chunkCount': bufferedChunks.length});
    for (final chunk in bufferedChunks) {
      await _handleIncomingChunk(chunk,
          transferSessionId: transferSessionId, finalizeIfReady: false);
    }
    await _finalizeIncomingTransferIfReady(
        transferSessionId: transferSessionId);
  }

  bool _incomingTransferReadyToFinalize({String? transferSessionId}) {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null) return false;
    return session.fileSink != null &&
        session.incomingTransferId != null &&
        session.endSignalPending &&
        _incomingWireBytesComplete(session) &&
        (session.expectedSize == 0
            ? session.receivedBytes == 0
            : session.receivedBytes >= session.expectedSize);
  }

  Future<void> _finalizeIncomingTransferIfReady(
      {String? transferSessionId}) async {
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null ||
        _sessionCancelMatches(
          session,
          transferId: session.incomingTransferId,
        ) ||
        !_incomingTransferReadyToFinalize(
            transferSessionId: transferSessionId)) {
      return;
    }
    session.endSignalPending = false;
    Zap.log('WebRTC: All bytes received and end signal pending, finalizing');
    _logTransferState('receive_finalize_after_deferred_end',
        transferId: session.incomingTransferId);
    await _flushDecryptedBuffer(session);
    await _finalizeFile(transferSessionId: transferSessionId);
  }
}
