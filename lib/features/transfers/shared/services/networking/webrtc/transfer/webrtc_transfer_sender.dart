part of '../webrtc_manager.dart';

extension WebRTCTransferSender on WebRTCManager {
  Future<WebRTCTransferFinalization> sendData({
    required String name,
    required int size,
    required Stream<List<int>> Function(int offset) createStream,
    String? transferId,
    String? transferSessionId,
    String? relativePath,
    String? sha256,
    String? sourcePath,
  }) async {
    if (transferSessionId != null) {
      bindOutgoingTransferToSession(
        transferSessionId: transferSessionId,
        transferId: transferId ?? transferSessionId,
        fileName: name,
        fileSize: size,
        sourcePath: sourcePath,
        relativePath: relativePath,
        sha256: sha256,
      );
      _throwIfTransferCancelled(
        transferSessionId,
        transferId: transferId ?? transferSessionId,
      );
    }
    final session = transferSessionId == null
        ? _session
        : _sessionStore.sessionFor(transferSessionId);
    if (session == null) {
      throw StateError(
          'Transfer session $transferSessionId is no longer active.');
    }
    final channel = session.dataChannel;
    if (channel == null ||
        channel.state != RTCDataChannelState.RTCDataChannelOpen) {
      _logTransferState('send_blocked_data_channel_closed',
          transferId: transferId,
          data: {
            'fileName': name,
            'fileSize': size,
          });
      throw Exception('Data channel not open. Wait for connection.');
    }
    const shouldCompress = false;
    final finalizationCompleter =
        transferId == null ? null : Completer<WebRTCTransferFinalization>();
    if (transferId != null) {
      _pendingTransferFinalizationAcks.remove(transferId);
      _pendingTransferFinalizationAcks[transferId] = finalizationCompleter!;
    }
    _logTransferState('send_started', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
      'compressed': shouldCompress,
    });
    session.outgoingStartedAt = DateTime.now();
    session.outgoingFirstByteAt = null;
    final effectiveTransferId = transferId ?? transferSessionId ?? name;
    await _ensureOutgoingAppLayerCrypto(
      session,
      transferId: effectiveTransferId,
    );
    final metadataMessage = await _buildOutgoingMetadataMessage(
      session,
      transferId: effectiveTransferId,
      name: name,
      size: size,
      shouldCompress: shouldCompress,
      relativePath: relativePath,
      sha256: sha256,
    );
    channel.send(RTCDataChannelMessage(jsonEncode(metadataMessage)));
    Zap.log('Metadata sent, waiting for acceptance...');
    _logTransferState('metadata_sent', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
      'compressed': shouldCompress,
    });
    session.transferAcceptanceCompleter = Completer<int>();
    int offset = 0;
    try {
      offset = await session.transferAcceptanceCompleter!.future
          .timeout(const Duration(minutes: 5));
      if (transferSessionId != null) {
        _throwIfTransferCancelled(
          transferSessionId,
          transferId: transferId ?? transferSessionId,
        );
      }
    } catch (e) {
      session.transferAcceptanceCompleter = null;
      _logTransferState('send_acceptance_failed',
          transferId: transferId,
          data: {
            'error': e.toString(),
          });
      throw Exception('Transfer failed or timed out: $e');
    }
    session.transferAcceptanceCompleter = null;
    if (offset > 0 && transferId != null) {
      for (final listener in List.of(_senderResumeListeners)) {
        listener(transferId, offset, size);
      }
    }
    Zap.log('Transfer accepted (resuming from $offset), starting stream...');
    _logTransferState('send_accepted', transferId: transferId, data: {
      'offset': offset,
      'fileSize': size,
    });
    int sent = offset;
    int lastLoggedSent = offset;
    var firstChunkLogged = false;
    final sendTuning = _sendTuningForProfile(session.connectionProfile);
    final chunkSize = sendTuning.chunkSize;
    final highWaterMark = sendTuning.highWaterMark;
    final lowWaterMark = sendTuning.lowWaterMark;
    final stream = createStream(offset);
    bool shouldLogProgress() {
      if (sent == size) return true;
      if (sent - lastLoggedSent >= 10 * 1024 * 1024) return true;
      if (size <= 0) return false;
      final currentProgress = sent / size;
      final previousProgress = lastLoggedSent / size;
      return (currentProgress >= 0.25 && previousProgress < 0.25) ||
          (currentProgress >= 0.50 && previousProgress < 0.50) ||
          (currentProgress >= 0.75 && previousProgress < 0.75);
    }

    final chunkBuffer = BytesBuilder(copy: false);

    Future<void> sendProcessedChunk(Uint8List plainChunk) async {
      if (transferSessionId != null) {
        _throwIfTransferCancelled(
          transferSessionId,
          transferId: transferId ?? transferSessionId,
        );
      }

      // Flow control check (receiver backpressure)
      if (session.isPausedByRemote) {
        Zap.log('FlowControl: Sender paused by remote. Waiting for resume...');
        session.flowControlCompleter ??= Completer<void>();
        await session.flowControlCompleter!.future;
        Zap.log('FlowControl: Sender resumed by remote.');
      }

      await _waitForBufferedAmountBelow(
        channel,
        highWaterMark: highWaterMark,
        lowWaterMark: lowWaterMark,
      );

      if (transferSessionId != null) {
        _throwIfTransferCancelled(
          transferSessionId,
          transferId: transferId ?? transferSessionId,
        );
      }

      final outgoingBinaryChunk = await _buildOutgoingBinaryChunk(
        session,
        plainChunk: plainChunk,
        transferId: effectiveTransferId,
        fileSize: size,
      );

      await channel.send(
        RTCDataChannelMessage.fromBinary(outgoingBinaryChunk),
      );

      sent += plainChunk.length;

      if (!firstChunkLogged) {
        firstChunkLogged = true;
        session.outgoingFirstByteAt = DateTime.now();
        _logTransferState('send_first_binary_chunk',
            transferId: transferId,
            data: {
              'chunkBytes': plainChunk.length,
              'sentBytes': sent,
              'fileSize': size,
              if (session.outgoingStartedAt != null)
                'elapsedMs': session.outgoingFirstByteAt!
                    .difference(session.outgoingStartedAt!)
                    .inMilliseconds,
            });
      }

      if (shouldLogProgress()) {
        _logTransferState('send_progress', transferId: transferId, data: {
          'sentBytes': sent,
          'fileSize': size,
          'bufferedAmount': channel.bufferedAmount,
        });
        lastLoggedSent = sent;
      }

      if (size > 0) {
        final progressId = transferId ?? transferSessionId;
        if (progressId != null) {
          for (final listener in List.of(_progressListeners)) {
            listener(progressId, sent / size);
          }
        }
      }
    }

    await for (final chunk in stream) {
      if (transferSessionId != null) {
        _throwIfTransferCancelled(
          transferSessionId,
          transferId: transferId ?? transferSessionId,
        );
      }

      chunkBuffer.add(chunk);

      while (chunkBuffer.length >= chunkSize) {
        final fullChunk = chunkBuffer.takeBytes();
        final toSend = Uint8List.sublistView(fullChunk, 0, chunkSize);
        final remainder = Uint8List.sublistView(fullChunk, chunkSize);

        await sendProcessedChunk(toSend);

        if (remainder.isNotEmpty) {
          chunkBuffer.add(remainder);
        }
      }
    }

    // Send any remaining bytes in the buffer
    if (chunkBuffer.length > 0) {
      await sendProcessedChunk(chunkBuffer.takeBytes());
    }
    while ((channel.bufferedAmount ?? 0) > 0) {
      if (transferSessionId != null) {
        _throwIfTransferCancelled(
          transferSessionId,
          transferId: transferId ?? transferSessionId,
        );
      }
      await _waitForBufferedAmountBelow(
        channel,
        highWaterMark: lowWaterMark,
        lowWaterMark: 0,
      );
    }
    await channel.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));
    _logTransferState('send_end_sent', transferId: transferId, data: {
      'sentBytes': sent,
      'fileSize': size,
    });
    if (finalizationCompleter == null) {
      final finalization = WebRTCTransferFinalization(
        transferId: transferId ?? transferSessionId ?? name,
        status: 'completed',
      );
      await _writeOutgoingTransferHistory(
        transferId: transferId,
        name: name,
        size: size,
        sourcePath: sourcePath,
        sha256: sha256,
        finalization: finalization,
      );
      _resetAppLayerCrypto(session, transferId: effectiveTransferId);
      return finalization;
    }
    late final WebRTCTransferFinalization finalization;
    try {
      finalization = await finalizationCompleter.future.timeout(
        const Duration(minutes: 2),
        onTimeout: () => throw TimeoutException(
          'Timed out waiting for the recipient to finish saving the file.',
        ),
      );
      _logTransferState('send_finalized_ack_completed',
          transferId: transferId,
          data: {
            'status': finalization.status,
            if (finalization.detail != null) 'detail': finalization.detail,
            if (finalization.actor != null) 'actor': finalization.actor,
            if (finalization.reason != null) 'reason': finalization.reason,
          });
    } finally {
      final pending = _pendingTransferFinalizationAcks[transferId];
      if (identical(pending, finalizationCompleter)) {
        _pendingTransferFinalizationAcks.remove(transferId);
      }
    }
    await _writeOutgoingTransferHistory(
      transferId: transferId,
      name: name,
      size: size,
      sourcePath: sourcePath,
      sha256: sha256,
      finalization: finalization,
    );
    _resetAppLayerCrypto(session, transferId: effectiveTransferId);
    return finalization;
  }
}
