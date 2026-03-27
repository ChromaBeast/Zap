part of '../webrtc_manager.dart';

extension WebRTCTransferSender on WebRTCManager {
  Future<void> _waitForBufferedAmountBelow(
    RTCDataChannel channel, {
    required int highWaterMark,
    required int lowWaterMark,
  }) async {
    if ((channel.bufferedAmount ?? 0) <= highWaterMark) return;

    final previousThreshold = channel.bufferedAmountLowThreshold;
    final previousOnBufferedAmountLow = channel.onBufferedAmountLow;
    final completer = Completer<void>();

    void completeIfReady([int? _]) {
      if (!completer.isCompleted &&
          (channel.bufferedAmount ?? 0) <= lowWaterMark) {
        completer.complete();
      }
    }

    channel.bufferedAmountLowThreshold = lowWaterMark;
    channel.onBufferedAmountLow = (amount) {
      previousOnBufferedAmountLow?.call(amount);
      completeIfReady(amount);
    };

    try {
      while ((channel.bufferedAmount ?? 0) > highWaterMark) {
        await Future.any([
          completer.future,
          Future<void>.delayed(const Duration(milliseconds: 10)),
        ]);
        completeIfReady();
      }
    } finally {
      channel.bufferedAmountLowThreshold = previousThreshold;
      channel.onBufferedAmountLow = previousOnBufferedAmountLow;
    }
  }

  Future<void> sendData({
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

    final compressible = CompressionUtils.shouldCompress(name) && size > 1024;
    // Compression stays off until the protocol tracks transmitted byte counts
    // end-to-end; the current metadata/progress flow assumes original size.
    const shouldCompress = false;
    _logTransferState('send_started', transferId: transferId, data: {
      'fileName': name,
      'fileSize': size,
      'compressible': compressible,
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

        if (sent == size ||
            sent - lastLoggedSent >= 512 * 1024 ||
            (size > 0 && sent / size >= 0.25 && lastLoggedSent / size < 0.25) ||
            (size > 0 && sent / size >= 0.50 && lastLoggedSent / size < 0.50) ||
            (size > 0 && sent / size >= 0.75 && lastLoggedSent / size < 0.75)) {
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

    try {
      final historyService = Get.find<HistoryService>();
      final historyId = transferId ?? const Uuid().v4();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: name,
        fileSize: size,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
        filePath: d.Value<String?>(sourcePath),
      ));
      if (Get.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = Get.find<TransferHistoryMetadataService>();
        metadata.attachToHistory(
          historyId,
          transferId: transferId,
          sourcePath: sourcePath,
          completedAt: DateTime.now(),
          status: 'completed',
          fallback: TransferHistoryMetadata(
            historyId: historyId,
            transferId: transferId,
            routeType: metadata.routeTypeForWebRtc(currentConnectionRoute),
            encrypted: true,
            verificationState: sha256 == null || sha256.isEmpty
                ? TransferVerificationState.none
                : TransferVerificationState.skipped,
            receiverLabel: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
            sourcePath: sourcePath,
            completedAt: DateTime.now(),
            status: 'completed',
          ),
        );
      }
      _logTransferState('send_history_written', transferId: transferId);
    } catch (e) {
      Get.log('Error logging history: $e');
      _logTransferState('send_history_failed', transferId: transferId, data: {
        'error': e.toString(),
      });
    }
  }
}
