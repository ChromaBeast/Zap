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
    const shouldCompress = false;
    final prep = await _prepareOutgoingSession(
      name: name,
      size: size,
      transferId: transferId,
      transferSessionId: transferSessionId,
      relativePath: relativePath,
      sha256: sha256,
      sourcePath: sourcePath,
      shouldCompress: shouldCompress,
    );
    final session = prep.session;
    final channel = prep.channel;
    final effectiveTransferId = prep.effectiveTransferId;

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

    final offset = await _waitForAcceptance(
      session,
      transferId: transferId,
      transferSessionId: transferSessionId,
      size: size,
    );

    int sent = offset;
    int lastLoggedSent = offset;
    var firstChunkLogged = false;
    // Throttle progress listener callbacks to ~100 ms to avoid per-chunk
    // work in notification and RTDB paths.
    int lastProgressNotifyMs = 0;
    const progressNotifyIntervalMs = 100;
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
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          final isDone = sent >= size;
          if (isDone || nowMs - lastProgressNotifyMs >= progressNotifyIntervalMs) {
            lastProgressNotifyMs = nowMs;
            final progress = sent / size;
            for (final listener in List.of(_progressListeners)) {
              listener(progressId, progress);
            }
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
        highWaterMark: 0,
        lowWaterMark: 0,
      );
    }

    await channel.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));
    _logTransferState('send_end_sent', transferId: transferId, data: {
      'sentBytes': sent,
      'fileSize': size,
    });

    return _finalizeOutgoingTransfer(
      session,
      transferId: transferId,
      transferSessionId: transferSessionId,
      name: name,
      size: size,
      sourcePath: sourcePath,
      sha256: sha256,
      effectiveTransferId: effectiveTransferId,
      finalizationCompleter: prep.finalizationCompleter,
    );
  }
}
