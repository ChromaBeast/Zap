part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerDataMessages on WebRTCManager {
  void _handleDataChannelTextMessage(
    RTCDataChannelMessage message, {
    required WebRTCTransferSession session,
    required RTCDataChannel channel,
    required String? transferSessionId,
    required WebRTCTransferSession? Function() existingSession,
  }) {
    final messageChars = message.text.length;
    if (_rejectControlOverrun(session,
        messageChars: messageChars, transferSessionId: transferSessionId)) {
      return;
    }
    session.pendingControlMessages += 1;
    session.pendingControlChars += messageChars;
    // A reset zeroes the counters, so a message of the earlier connection
    // neither runs nor gives its share back afterwards.
    final generation = session.connectionGeneration;
    session.controlQueue = session.controlQueue.then((_) async {
      if (session.connectionGeneration != generation) return;
      try {
        await _processControlMessage(
          message,
          session: session,
          transferSessionId: transferSessionId,
        );
      } catch (e) {
        Zap.log('Ignoring malformed data channel message: $e');
        _logTransferState('data_channel_message_malformed',
            transferId: transferSessionId, data: {'error': e.toString()});
      } finally {
        if (session.connectionGeneration == generation) {
          session.pendingControlMessages -= 1;
          session.pendingControlChars -= messageChars;
        }
      }
    }).catchError((e) {
      Zap.log('Error in controlQueue sequence: $e');
    });
  }

  Future<void> _processControlMessage(
    RTCDataChannelMessage message, {
    required WebRTCTransferSession session,
    required String? transferSessionId,
  }) async {
    final decoded = jsonDecode(message.text);
    if (decoded is! Map) throw FormatException('Expected message object');
    final data = Map<String, dynamic>.from(decoded);
    final messageType = data['type']?.toString();
    final messageTransferId =
        data['id']?.toString() ?? data['transferId']?.toString();
    // Senders no longer emit `p2p_progress` — the receiver derives progress
    // from receivedBytes/expectedSize — but builds still rolling out send it
    // ~10x/second. It falls through to a no-op below; this guard keeps it
    // from also costing a payload build + sanitize, two Crashlytics log
    // calls, two buffered log-file lines and a telemetry record per frame,
    // and from evicting the 250-entry debug ring buildDebugReport needs.
    final isHighFrequencyMessage = messageType == 'p2p_progress';
    if (!isHighFrequencyMessage) {
      _logTransferState('data_channel_message_text',
          transferId: messageTransferId ?? transferSessionId,
          data: {'messageType': messageType});
    }
    if (_sessionCancelMatches(session, transferId: messageTransferId) &&
        messageType != 'cancel') {
      if (!isHighFrequencyMessage) {
        _logTransferState('data_channel_message_ignored_cancelled',
            transferId: messageTransferId ?? transferSessionId,
            data: {'messageType': messageType});
      }
      return;
    }
    switch (messageType) {
      case 'crypto_init':
        await _handleIncomingCryptoInit(session, data,
            transferSessionId: transferSessionId);
      case 'crypto_ready':
        await _handleIncomingCryptoReady(session, data);
      case 'metadata':
      case 'metadata_encrypted':
        await _handleMetadataMessage(session, data,
            messageType: messageType!,
            messageTransferId: messageTransferId,
            transferSessionId: transferSessionId);
      case 'end':
        await _handleEndMessage(session, data,
            transferSessionId: transferSessionId);
      case 'receive_finalized':
        _handleReceiveFinalizedMessage(session, data);
      case 'accept':
        session.transferAcceptanceCompleter?.complete(
          (data['offset'] as num?)?.toInt() ?? 0,
        );
      case 'reject':
        session.transferAcceptanceCompleter?.completeError('Rejected');
      case 'lan_upgrade_offer':
      case 'lan_ack':
      case 'lan_fallback':
      case 'lan_flush':
        await _handleLanControlMessage(session, data, messageType!);
      case 'cancel':
        await _handleRemoteCancel(session, data,
            messageTransferId: messageTransferId,
            transferSessionId: transferSessionId);
      case 'pause_transfer':
      case 'resume_transfer':
        _applyRemoteFlowControl(session,
            paused: messageType == 'pause_transfer');
    }
  }

  void _applyRemoteFlowControl(
    WebRTCTransferSession session, {
    required bool paused,
  }) {
    if (paused) {
      session.isPausedByRemote = true;
      session.flowControlCompleter ??= Completer<void>();
      Zap.log('FlowControl: Received pause_transfer from remote.');
    } else {
      session.isPausedByRemote = false;
      final completer = session.flowControlCompleter;
      session.flowControlCompleter = null;
      if (completer != null && !completer.isCompleted) completer.complete();
      Zap.log('FlowControl: Received resume_transfer from remote.');
    }
  }

  Future<void> _handleMetadataMessage(
    WebRTCTransferSession session,
    Map<String, dynamic> data, {
    required String messageType,
    required String? messageTransferId,
    required String? transferSessionId,
  }) async {
    if (messageType == 'metadata') {
      if (_rejectUnencryptedIncomingMetadata(session,
          transferId: messageTransferId)) {
        return;
      }
      final metadata = IncomingTransferMetadata.fromMap(data);
      await _handleIncomingMetadata(metadata,
          transferSessionId: transferSessionId);
    } else {
      final generation = session.connectionGeneration;
      final metadata = IncomingTransferMetadata.fromMap(
        await _decryptIncomingMetadata(session, data),
      );
      if (session.connectionGeneration != generation) return;
      await _handleIncomingMetadata(metadata,
          transferSessionId: transferSessionId);
    }
  }

  Future<void> _handleEndMessage(
    WebRTCTransferSession session,
    Map<String, dynamic> data, {
    required String? transferSessionId,
  }) async {
    final generation = session.connectionGeneration;
    await _applyIncomingEndTrailer(session, data);
    if (session.connectionGeneration != generation) return;
    session.endSignalPending = true;
    Zap.log('WebRTC: end received, checking if finalization is ready');
    _logTransferState('receive_end_pending',
        transferId: session.incomingTransferId ?? transferSessionId,
        data: {
          'receivedBytes': session.receivedBytes,
          'expectedBytes': session.expectedSize,
        });
    await _finalizeIncomingTransferIfReady(
        transferSessionId: transferSessionId);
  }

  void _handleReceiveFinalizedMessage(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
  ) {
    final finalization = WebRTCTransferFinalization.fromMap(data);
    // The waiting acks are shared by all sessions; a peer may only confirm
    // the file that was sent to it.
    final waiter = _pendingTransferFinalizationAcks[finalization.transferId];
    if (waiter == null || !identical(waiter, session.awaitingAck)) {
      _logTransferState('receive_finalized_ignored_foreign',
          transferId: finalization.transferId);
      return;
    }
    _pendingTransferFinalizationAcks.remove(finalization.transferId);
    session.awaitingAck = null;
    waiter.complete(finalization);
    _logTransferState('receive_finalized_ack',
        transferId: finalization.transferId,
        data: {
          'status': finalization.status,
          if (finalization.detail != null) 'detail': finalization.detail,
          if (finalization.actor != null) 'actor': finalization.actor,
          if (finalization.reason != null) 'reason': finalization.reason,
        });
  }

  Future<void> _handleLanControlMessage(
    WebRTCTransferSession session,
    Map<String, dynamic> data,
    String messageType,
  ) async {
    switch (messageType) {
      case 'lan_upgrade_offer':
        await _handleLanUpgradeOffer(session, data);
      case 'lan_ack':
        final link = session.lanSend;
        if (link != null && data['id'] == link.transferId) {
          link.onAck((data['n'] as num?)?.toInt() ?? 0);
        }
      case 'lan_fallback':
        final link = session.lanSend;
        if (link != null && data['id'] == link.transferId) {
          link.onFallback((data['next'] as num?)?.toInt() ?? 0);
        }
      case 'lan_flush':
        _handleLanFlush(session, data);
    }
  }

  /// Handles one arriving binary frame.
  ///
  /// Everything above the `dataQueue` chain runs synchronously in the data
  /// channel's message callback, which matters twice over:
  ///
  ///  * Flow control only observes real backlog if `pendingWriteBytes` grows as
  ///    frames arrive, not inside the queue closure that also decrements it.
  ///    A sender that ignores pause requests is cut off at a hard cap.
  ///  * Dispatching decryption here lets the cipher pool chew through several
  ///    frames while the head frame is still being written to disk. The queue
  ///    then serialises only the writes, which is the part that must stay
  ///    ordered.
  void _handleDataChannelBinaryMessage(
    RTCDataChannelMessage message, {
    required WebRTCTransferSession session,
    required RTCDataChannel channel,
    required String? transferSessionId,
    WebRTCChunkCipher? cipher,
  }) {
    if (_sessionCancelMatches(session,
        transferId: session.incomingTransferId)) {
      _logTransferState('receive_chunk_ignored_cancelled',
          transferId: session.incomingTransferId ?? transferSessionId,
          data: {'chunkBytes': message.binary.length});
      return;
    }

    final frameBytes = message.binary.length;
    // First-frame wire latency must be stamped on arrival, not in the queue.
    final arrivedAt =
        session.incomingFirstByteAt == null ? DateTime.now() : null;

    session.pendingWriteBytes += frameBytes;
    _refreshReceiveFlowControlMarks(session);
    if (_rejectReceiveOverrun(session,
        frameBytes: frameBytes, transferSessionId: transferSessionId)) {
      return;
    }
    _maybePauseRemoteSender(session, channel: channel);

    // Chunk indexes are taken synchronously, so dispatch order fixes order.
    final decrypted =
        _decodeIncomingBinaryChunk(session, message.binary, cipher: cipher);

    session.dataQueue = session.dataQueue
        .then((_) => _writeQueuedChunk(
              session,
              channel: channel,
              decrypted: decrypted,
              frameBytes: frameBytes,
              arrivedAt: arrivedAt,
              transferSessionId: transferSessionId,
            ))
        .catchError((e) {
      Zap.log('Error in dataQueue sequence: $e');
      final transferId = session.incomingTransferId;
      if (transferId != null) {
        unawaited(cancelActiveTransfer(
          transferId: transferId,
          transferSessionId: transferSessionId,
          actor: 'receiver',
          reason: 'write_error',
        ));
      }
    });
  }

  Future<void> _writeQueuedChunk(
    WebRTCTransferSession session, {
    required RTCDataChannel channel,
    required Future<Uint8List> decrypted,
    required int frameBytes,
    required DateTime? arrivedAt,
    required String? transferSessionId,
  }) async {
    try {
      if (_sessionCancelMatches(session,
          transferId: session.incomingTransferId)) {
        decrypted.ignore();
        _logTransferState('receive_chunk_ignored_cancelled',
            transferId: session.incomingTransferId ?? transferSessionId,
            data: {'chunkBytes': frameBytes});
        return;
      }
      final chunk = await decrypted;
      if (session.fileSink == null) {
        _bufferChunkBeforeSink(session, chunk,
            transferSessionId: transferSessionId);
        return;
      }
      if (session.incomingTransferId != null &&
          session.expectedSize > 0 &&
          session.incomingFirstByteAt == null) {
        session.incomingFirstByteAt = arrivedAt ?? DateTime.now();
        _logTransferState('data_channel_first_binary_chunk',
            transferId: session.incomingTransferId,
            data: {
              'chunkBytes': frameBytes,
              if (session.outgoingStartedAt != null)
                'elapsedMs': session.incomingFirstByteAt!
                    .difference(session.outgoingStartedAt!)
                    .inMilliseconds,
            });
      }
      await _handleIncomingChunk(chunk, transferSessionId: transferSessionId);
    } finally {
      session.pendingWriteBytes -= frameBytes;
      if (session.pendingWriteBytes < 0) session.pendingWriteBytes = 0;
      _maybeResumeRemoteSender(session, channel: channel);
    }
  }

  void _bufferChunkBeforeSink(
    WebRTCTransferSession session,
    Uint8List chunk, {
    required String? transferSessionId,
  }) {
    if (session.bufferedIncomingChunks.length >= 256) {
      Zap.log(
          'WebRTC: Pre-sink buffer cap (256 chunks) exceeded. Closing channel.');
      unawaited(cancelActiveTransfer(
        transferId: session.incomingTransferId,
        transferSessionId: transferSessionId,
        actor: 'receiver',
        reason: 'buffer_overflow',
      ));
      return;
    }
    // Decrypted, not raw: the nonce counter advances per frame, so frames
    // are only decryptable in arrival order. Buffering them raw and
    // replaying them through _handleIncomingChunk once the sink opened
    // wrote ciphertext to the file.
    session.bufferedIncomingChunks.add(chunk);
    _logTransferState('receive_chunk_buffered_pre_metadata',
        transferId: session.incomingTransferId ?? transferSessionId,
        data: {
          'chunkBytes': chunk.length,
          'bufferedCount': session.bufferedIncomingChunks.length,
        });
  }

  /// Derives the receive-side watermarks from the session's connection profile,
  /// recomputing only when the profile changes. The send tuning is halved
  /// because the receiver's backlog is bounded by disk throughput rather than by
  /// the SCTP send buffer.
  void _refreshReceiveFlowControlMarks(WebRTCTransferSession session) {
    if (session.rxTunedProfile == session.connectionProfile) return;
    final tuning = _sendTuningForProfile(session.connectionProfile);
    session.rxHighWaterMark = tuning.highWaterMark ~/ 2;
    session.rxLowWaterMark = tuning.lowWaterMark ~/ 2;
    session.rxTunedProfile = session.connectionProfile;
  }

  void _maybePauseRemoteSender(
    WebRTCTransferSession session, {
    required RTCDataChannel channel,
  }) {
    if (session.isSenderPaused ||
        session.pendingWriteBytes <= session.rxHighWaterMark) {
      return;
    }
    session.isSenderPaused = true;
    channel.send(RTCDataChannelMessage(jsonEncode({
      'type': 'pause_transfer',
      'id': session.incomingTransferId,
    })));
    Zap.log(
      'FlowControl: Receiver buffer high (${session.pendingWriteBytes} bytes > '
      '${session.rxHighWaterMark}). '
      'Sent pause_transfer for ${session.incomingTransferId}.',
    );
  }

  void _maybeResumeRemoteSender(
    WebRTCTransferSession session, {
    required RTCDataChannel channel,
  }) {
    if (!session.isSenderPaused ||
        session.pendingWriteBytes > session.rxLowWaterMark) {
      return;
    }
    session.isSenderPaused = false;
    channel.send(RTCDataChannelMessage(jsonEncode({
      'type': 'resume_transfer',
      'id': session.incomingTransferId,
    })));
    Zap.log(
      'FlowControl: Receiver buffer low (${session.pendingWriteBytes} bytes <= '
      '${session.rxLowWaterMark}). '
      'Sent resume_transfer for ${session.incomingTransferId}.',
    );
  }
}
