part of '../webrtc_manager.dart';

extension WebRTCTransferSenderPayload on WebRTCManager {
  /// Frames [source] into chunks and hands them to the channel under flow
  /// control, keeping several chunks in the cipher pool at once.
  Future<void> _sendOutgoingPayload(
    WebRTCTransferSession session, {
    required RTCDataChannel channel,
    required Stream<List<int>> source,
    required _OutgoingProgress progress,
    required String effectiveTransferId,
    required String? transferId,
    required String? transferSessionId,
  }) {
    return _OutgoingPayloadPump(
      manager: this,
      session: session,
      channel: channel,
      progress: progress,
      effectiveTransferId: effectiveTransferId,
      transferId: transferId,
      transferSessionId: transferSessionId,
    ).run(source);
  }
}

/// One file's chunk pipeline: fills chunk buffers from the source, seals them
/// in the cipher pool and sends the oldest while later ones are still being
/// sealed.
class _OutgoingPayloadPump {
  _OutgoingPayloadPump({
    required this.manager,
    required this.session,
    required this.channel,
    required this.progress,
    required this.effectiveTransferId,
    required this.transferId,
    required this.transferSessionId,
  })  : size = progress.size,
        _tuning = _sendTuningForProfile(session.connectionProfile) {
    window = _tuning.newWindow();
    // Encryption runs on the cipher pool's isolates, so several chunks can be
    // ciphering while earlier frames are still being handed to the channel.
    final cipherConcurrency = session.cryptoState?.cipherPool?.concurrency ?? 1;
    maxInFlight = cipherConcurrency + 1;
  }

  final WebRTCManager manager;
  final WebRTCTransferSession session;
  final RTCDataChannel channel;
  final _OutgoingProgress progress;
  final String effectiveTransferId;
  final String? transferId;
  final String? transferSessionId;
  final int size;
  final _WebRTCSendTuning _tuning;
  late final WebRTCAdaptiveSendWindow window;
  late final int maxInFlight;

  final inFlight = <_PendingOutgoingChunk>[];
  final freeBuffers = <Uint8List>[];
  bool _firstChunkLogged = false;

  int get chunkSize => _tuning.chunkSize;

  void throwIfCancelled() {
    final id = transferSessionId;
    if (id == null) return;
    manager._throwIfTransferCancelled(id, transferId: transferId ?? id);
  }

  Uint8List takeBuffer() =>
      freeBuffers.isNotEmpty ? freeBuffers.removeLast() : Uint8List(chunkSize);

  void dispatchChunk(Uint8List plainChunk, {Uint8List? recyclableBuffer}) {
    // The chunk index is assigned synchronously, so dispatch order fixes
    // frame order even though the futures resolve out of order.
    final lanIndex =
        manager._lanLinkActive(session) ? session.outgoingChunkIndex++ : null;
    inFlight.add(_PendingOutgoingChunk(
      frame: lanIndex != null
          ? manager._buildLanFrame(session, session.lanSend!,
              plainChunk: plainChunk, chunkIndex: lanIndex, fileSize: size)
          : manager._buildOutgoingBinaryChunk(
              session,
              plainChunk: plainChunk,
              transferId: effectiveTransferId,
              fileSize: size,
            ),
      plain: plainChunk,
      plainLength: plainChunk.length,
      recyclableBuffer: recyclableBuffer,
      lanIndex: lanIndex,
    ));
  }

  Future<void> replayOnChannel() => manager._lanFallbackToChannel(
        session,
        inFlight,
        transferId: effectiveTransferId,
        fileSize: size,
      );

  Future<void> sendOldestChunk() async {
    final pending = inFlight.removeAt(0);
    throwIfCancelled();

    if (session.isPausedByRemote) {
      Zap.log('FlowControl: Sender paused by remote. Waiting for resume...');
      session.flowControlCompleter ??= Completer<void>();
      await session.flowControlCompleter!.future;
      Zap.log('FlowControl: Sender resumed by remote.');
    }

    final lanIndex = pending.lanIndex;
    final link = session.lanSend;
    if (lanIndex != null && link != null) {
      // Retained until the receiver acks it, so the buffer is released by
      // the link rather than recycled here.
      final sent = await link.send(
        WebRTCLanRetainedChunk(
          index: lanIndex,
          plain: pending.plain,
          recyclable: pending.recyclableBuffer,
        ),
        await pending.frame,
      );
      if (!sent) await replayOnChannel();
    } else {
      await _sendOnChannel(pending);
    }

    if (pending.counted) return;
    progress.wireSent += pending.plainLength;
    _logFirstChunkOnce(pending);
    progress.logIfDue({
      'highWaterMark': window.highWaterMark,
      if (window.drainBytesPerSecond != null)
        'drainBytesPerSecond': window.drainBytesPerSecond!.round(),
    });
    progress.notify(force: progress.sent >= size);
  }

  Future<void> _sendOnChannel(_PendingOutgoingChunk pending) async {
    await manager._waitForBufferedAmountBelow(
      channel,
      highWaterMark: window.highWaterMark,
      lowWaterMark: window.lowWaterMark,
      onDrained: window.recordDrain,
    );

    throwIfCancelled();

    final frame = await pending.frame;
    await channel.send(RTCDataChannelMessage.fromBinary(frame));

    // Safe to reuse only now: with encryption off the frame *is* the
    // buffer, and the channel has taken its own copy by the time send
    // completes.
    final recyclable = pending.recyclableBuffer;
    if (recyclable != null && freeBuffers.length < maxInFlight) {
      freeBuffers.add(recyclable);
    }
  }

  void _logFirstChunkOnce(_PendingOutgoingChunk pending) {
    if (_firstChunkLogged) return;
    _firstChunkLogged = true;
    session.outgoingFirstByteAt = DateTime.now();
    manager._logTransferState('send_first_binary_chunk',
        transferId: transferId,
        data: {
          'chunkBytes': pending.plainLength,
          'sentBytes': progress.sent,
          'fileSize': size,
          if (session.outgoingStartedAt != null)
            'elapsedMs': session.outgoingFirstByteAt!
                .difference(session.outgoingStartedAt!)
                .inMilliseconds,
        });
  }

  Future<void> run(Stream<List<int>> source) async {
    final lanLink = session.lanSend;
    lanLink?.onRelease = (buffer) {
      if (freeBuffers.length < maxInFlight) freeBuffers.add(buffer);
    };

    var buffer = takeBuffer();
    var bytesInBuffer = 0;

    try {
      var lastYieldMs = DateTime.now().millisecondsSinceEpoch;

      await for (final chunk in source) {
        throwIfCancelled();
        progress.wirePulled += chunk.length;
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
              while (inFlight.length > maxInFlight) {
                await sendOldestChunk();
              }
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

      if (progress.offset + progress.sourceRead != size) {
        throw StateError('Source length differs from its declared size.');
      }
      if (bytesInBuffer > 0) {
        dispatchChunk(Uint8List.sublistView(buffer, 0, bytesInBuffer));
      }
      await _drainInFlight();
    } finally {
      // Abandoned on a cancel or read error: drop the frames so their pool
      // errors do not surface as unhandled async errors.
      for (final pending in inFlight) {
        pending.frame.ignore();
      }
      inFlight.clear();
    }
  }

  Future<void> _drainInFlight() async {
    while (inFlight.isNotEmpty) {
      await sendOldestChunk();
    }
    if (manager._lanLinkActive(session) &&
        !await manager._confirmLanDelivery(session)) {
      // The socket died with frames unconfirmed: replay them on the channel.
      await replayOnChannel();
      while (inFlight.isNotEmpty) {
        await sendOldestChunk();
      }
    }
  }
}
