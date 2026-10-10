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
    ShareContentKind contentKind = ShareContentKind.file,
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
    Zap.maybeFind<TransferHistoryMetadataService>()
        ?.stageContentKind(effectiveTransferId, contentKind);

    final metadataMessage = await _buildOutgoingMetadataMessage(
      session,
      contentKind: contentKind,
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
    int lastProgressLogMs = 0;
    var firstChunkLogged = false;
    // Throttle progress listener callbacks to ~100 ms to avoid per-chunk
    // work in notification and RTDB paths.
    int lastProgressNotifyMs = 0;
    const progressNotifyIntervalMs = 100;
    // _logTransferState is not cheap — a payload build, a sanitize pass, a
    // Crashlytics breadcrumb and a telemetry record each time — so the interval
    // between progress records has to be bounded in time, not in bytes. The old
    // every-10-MB rule fired ten times a second on a fast LAN link.
    const progressLogIntervalMs = 2000;
    final sendTuning = _sendTuningForProfile(session.connectionProfile);
    final chunkSize = sendTuning.chunkSize;
    final highWaterMark = sendTuning.highWaterMark;
    final lowWaterMark = sendTuning.lowWaterMark;
    final stream = createStream(offset);

    bool shouldLogProgress() {
      if (sent == size) return true;
      if (size <= 0) return false;
      final currentProgress = sent / size;
      final previousProgress = lastLoggedSent / size;
      final crossedQuartile =
          (currentProgress >= 0.25 && previousProgress < 0.25) ||
              (currentProgress >= 0.50 && previousProgress < 0.50) ||
              (currentProgress >= 0.75 && previousProgress < 0.75);
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      final due = crossedQuartile ||
          (sent > lastLoggedSent &&
              nowMs - lastProgressLogMs >= progressLogIntervalMs);
      if (due) lastProgressLogMs = nowMs;
      return due;
    }

    final progressId = transferId ?? transferSessionId;

    // `sent` counts plaintext bytes handed to channel.send, and the SCTP send
    // buffer can hold megabytes of those before the peer sees any of them —
    // reporting it directly drives the sender's UI to 100% while the receiver
    // is still writing. Netting out bufferedAmount tracks bytes actually on the
    // wire. bufferedAmount counts encrypted frames (20 bytes of length + MAC
    // per chunk), so this under-reports by ~0.008% of a 256 KB chunk while
    // frames are queued; the clamp absorbs that and the drain-loop flush below
    // delivers the exact 1.0.
    //
    // Local listeners only. The receiver derives its own progress from
    // receivedBytes/expectedSize, keyed on the same transferId, so forwarding
    // this over the channel would add ~10 frames/sec of redundant traffic.
    void notifyProgress({required bool force}) {
      if (size <= 0 || progressId == null) return;
      final nowMs = DateTime.now().millisecondsSinceEpoch;
      if (!force && nowMs - lastProgressNotifyMs < progressNotifyIntervalMs) {
        return;
      }
      lastProgressNotifyMs = nowMs;
      final onWire = sent - (channel.bufferedAmount ?? 0);
      final progress = (onWire / size).clamp(0.0, 1.0);
      for (final listener in List.of(_progressListeners)) {
        listener(progressId, progress);
      }
    }

    void throwIfCancelled() {
      if (transferSessionId == null) return;
      _throwIfTransferCancelled(
        transferSessionId,
        transferId: transferId ?? transferSessionId,
      );
    }

    // Encryption runs on the cipher pool's isolates, so several chunks can be
    // ciphering while earlier frames are still being handed to the channel.
    // Previously each chunk was encrypted and sent strictly in turn, which left
    // every core but one idle for the duration of each frame. The window is
    // sized to the pool so all workers stay busy while the head frame is being
    // sent; going wider only buys queued memory.
    final cipherConcurrency = session.cryptoState?.cipherPool?.concurrency ?? 1;
    final maxInFlight = cipherConcurrency + 1;
    final inFlight = <_PendingOutgoingChunk>[];
    final freeBuffers = <Uint8List>[];

    Uint8List takeBuffer() => freeBuffers.isNotEmpty
        ? freeBuffers.removeLast()
        : Uint8List(chunkSize);

    void dispatchChunk(Uint8List plainChunk, {Uint8List? recyclableBuffer}) {
      // _buildOutgoingBinaryChunk assigns the chunk index synchronously, so
      // dispatch order fixes frame order even though the futures resolve out of
      // order.
      inFlight.add(_PendingOutgoingChunk(
        frame: _buildOutgoingBinaryChunk(
          session,
          plainChunk: plainChunk,
          transferId: effectiveTransferId,
          fileSize: size,
        ),
        plainLength: plainChunk.length,
        recyclableBuffer: recyclableBuffer,
      ));
    }

    Future<void> sendOldestChunk() async {
      final pending = inFlight.removeAt(0);
      throwIfCancelled();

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

      throwIfCancelled();

      final frame = await pending.frame;
      await channel.send(RTCDataChannelMessage.fromBinary(frame));

      // Safe to reuse only now: with encryption off the frame *is* the buffer,
      // and the channel has taken its own copy by the time send completes.
      final recyclable = pending.recyclableBuffer;
      if (recyclable != null && freeBuffers.length < maxInFlight) {
        freeBuffers.add(recyclable);
      }

      sent += pending.plainLength;

      if (!firstChunkLogged) {
        firstChunkLogged = true;
        session.outgoingFirstByteAt = DateTime.now();
        _logTransferState('send_first_binary_chunk',
            transferId: transferId,
            data: {
              'chunkBytes': pending.plainLength,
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

      notifyProgress(force: sent >= size);
    }

    var buffer = takeBuffer();
    var bytesInBuffer = 0;

    try {
      var lastYieldMs = DateTime.now().millisecondsSinceEpoch;

      await for (final chunk in stream) {
        throwIfCancelled();

        var chunkOffset = 0;
        while (chunkOffset < chunk.length) {
          final space = chunkSize - bytesInBuffer;
          final toCopy = chunk.length - chunkOffset < space
              ? chunk.length - chunkOffset
              : space;
          buffer.setRange(
              bytesInBuffer, bytesInBuffer + toCopy, chunk, chunkOffset);
          bytesInBuffer += toCopy;
          chunkOffset += toCopy;

          if (bytesInBuffer == chunkSize) {
            dispatchChunk(buffer, recyclableBuffer: buffer);
            bytesInBuffer = 0;
            if (inFlight.length >= maxInFlight) {
              await sendOldestChunk();
              final nowMs = DateTime.now().millisecondsSinceEpoch;
              if (nowMs - lastYieldMs >= 32) {
                lastYieldMs = nowMs;
                await Future<void>.delayed(Duration.zero);
              }
            }
            buffer = takeBuffer();
          }
        }
      }

      if (bytesInBuffer > 0) {
        dispatchChunk(Uint8List.sublistView(buffer, 0, bytesInBuffer));
      }

      while (inFlight.isNotEmpty) {
        await sendOldestChunk();
      }
    } finally {
      // Abandoned on a cancel or read error: drop the frames so their pool
      // errors do not surface as unhandled async errors.
      for (final pending in inFlight) {
        pending.frame.ignore();
      }
      inFlight.clear();
    }

    while ((channel.bufferedAmount ?? 0) > 0) {
      throwIfCancelled();
      await _waitForBufferedAmountBelow(
        channel,
        highWaterMark: 0,
        lowWaterMark: 0,
      );
    }

    notifyProgress(force: true);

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
