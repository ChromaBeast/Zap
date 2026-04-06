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
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    if (_dataChannel == null ||
        _dataChannel!.state != RTCDataChannelState.RTCDataChannelOpen) {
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

    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
      'type': 'metadata',
      'id': transferId,
      'name': name,
      'size': size,
      'compressed': shouldCompress,
      if (relativePath != null) 'relativePath': relativePath,
      if (sha256 != null) 'sha256': sha256,
    })));

    Get.log('Metadata sent, waiting for acceptance...');
    _logTransferState('metadata_sent', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
      'compressed': shouldCompress,
    });

    _transferAcceptanceCompleter = Completer<int>();
    int offset = 0;
    try {
      offset = await _transferAcceptanceCompleter!.future
          .timeout(const Duration(minutes: 5));
    } catch (e) {
      _transferAcceptanceCompleter = null;
      _logTransferState('send_acceptance_failed',
          transferId: transferId,
          data: {
            'error': e.toString(),
          });
      throw Exception('Transfer failed or timed out: $e');
    }
    _transferAcceptanceCompleter = null;

    if (offset > 0 && transferId != null) {
      for (final listener in List.of(_senderResumeListeners)) {
        listener(transferId, offset, size);
      }
    }

    Get.log('Transfer accepted (resuming from $offset), starting stream...');
    _logTransferState('send_accepted', transferId: transferId, data: {
      'offset': offset,
      'fileSize': size,
    });

    final channel = _dataChannel!;
    int sent = offset;
    int lastLoggedSent = offset;
    var firstChunkLogged = false;
    const chunkSize = 64 * 1024;
    const highWaterMark = 512 * 1024;
    const lowWaterMark = 256 * 1024;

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

    await for (final chunk in stream) {
      final processedChunk = Uint8List.fromList(chunk);

      int chunkOffset = 0;
      while (chunkOffset < processedChunk.length) {
        final end = (chunkOffset + chunkSize < processedChunk.length)
            ? chunkOffset + chunkSize
            : processedChunk.length;
        final subChunk = processedChunk.sublist(chunkOffset, end);

        await _waitForBufferedAmountBelow(
          channel,
          highWaterMark: highWaterMark,
          lowWaterMark: lowWaterMark,
        );

        await channel.send(
          RTCDataChannelMessage.fromBinary(Uint8List.fromList(subChunk)),
        );
        chunkOffset = end;
        sent += subChunk.length;
        if (!firstChunkLogged) {
          firstChunkLogged = true;
          _logTransferState('send_first_binary_chunk',
              transferId: transferId,
              data: {
                'chunkBytes': subChunk.length,
                'sentBytes': sent,
                'fileSize': size,
              });
        }

        if (shouldLogProgress()) {
          _logTransferState('send_progress', transferId: transferId, data: {
            'sentBytes': sent,
            'fileSize': size,
            'bufferedAmount': _dataChannel?.bufferedAmount,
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
    }

    while ((channel.bufferedAmount ?? 0) > 0) {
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
    return finalization;
  }
}
