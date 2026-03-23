part of '../webrtc_manager.dart';

extension WebRTCTransferSender on WebRTCManager {
  Future<void> sendData({
    required String name,
    required int size,
    required Stream<List<int>> Function(int offset) createStream,
    String? transferId,
    String? transferSessionId,
    String? relativePath,
    String? sha256,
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

    final shouldCompress = CompressionUtils.shouldCompress(name) && size > 1024;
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

    int sent = offset;
    int lastLoggedSent = offset;
    const chunkSize = 16384;

    final stream = createStream(offset);

    await for (final chunk in stream) {
      final processedChunk = (shouldCompress && offset == 0)
          ? CompressionUtils.compress(chunk)
          : Uint8List.fromList(chunk);

      int chunkOffset = 0;
      while (chunkOffset < processedChunk.length) {
        final end = (chunkOffset + chunkSize < processedChunk.length)
            ? chunkOffset + chunkSize
            : processedChunk.length;
        final subChunk = processedChunk.sublist(chunkOffset, end);

        while (_dataChannel!.bufferedAmount! > chunkSize * 4) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

        _dataChannel!.send(
            RTCDataChannelMessage.fromBinary(Uint8List.fromList(subChunk)));
        chunkOffset = end;
        sent += subChunk.length;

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

    while ((_dataChannel?.bufferedAmount ?? 0) > 0) {
      await Future.delayed(const Duration(milliseconds: 20));
    }

    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));
    _logTransferState('send_end_sent', transferId: transferId, data: {
      'sentBytes': sent,
      'fileSize': size,
    });

    try {
      final historyService = Get.find<HistoryService>();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: transferId ?? const Uuid().v4(),
        fileName: name,
        fileSize: size,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));
      _logTransferState('send_history_written', transferId: transferId);
    } catch (e) {
      Get.log('Error logging history: $e');
      _logTransferState('send_history_failed', transferId: transferId, data: {
        'error': e.toString(),
      });
    }
  }
}
