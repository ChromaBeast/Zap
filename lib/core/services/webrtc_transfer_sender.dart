part of 'webrtc_manager.dart';

extension WebRTCTransferSender on WebRTCManager {
  Future<void> sendData({
    required String name,
    required int size,
    required Stream<List<int>> Function(int offset) createStream,
    String? transferId,
  }) async {
    if (_dataChannel == null ||
        _dataChannel!.state != RTCDataChannelState.RTCDataChannelOpen) {
      throw Exception('Data channel not open. Wait for connection.');
    }

    final shouldCompress = CompressionUtils.shouldCompress(name) && size > 1024;

    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({
      'type': 'metadata',
      'id': transferId,
      'name': name,
      'size': size,
      'compressed': shouldCompress,
    })));

    Get.log('Metadata sent, waiting for acceptance...');

    _transferAcceptanceCompleter = Completer<int>();
    int offset = 0;
    try {
      offset = await _transferAcceptanceCompleter!.future
          .timeout(const Duration(minutes: 1));
    } catch (e) {
      _transferAcceptanceCompleter = null;
      throw Exception('Transfer failed or timed out: $e');
    }
    _transferAcceptanceCompleter = null;

    if (offset > 0 && transferId != null) {
      for (final listener in List.of(_senderResumeListeners)) {
        listener(transferId, offset, size);
      }
    }

    Get.log('Transfer accepted (resuming from $offset), starting stream...');

    int sent = offset;
    const chunkSize = 16384; // 16KB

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

        while (_dataChannel!.bufferedAmount! > chunkSize * 20) {
          await Future.delayed(const Duration(milliseconds: 50));
        }

        _dataChannel!.send(
            RTCDataChannelMessage.fromBinary(Uint8List.fromList(subChunk)));
        chunkOffset = end;
        sent += subChunk.length;

        if (size > 0) {
          final progressId = transferId ?? _activeTransferSessionId;
          if (progressId != null) {
            for (final listener in List.of(_progressListeners)) {
              listener(progressId, sent / size);
            }
          }
        }
      }
    }

    _dataChannel!.send(RTCDataChannelMessage(jsonEncode({'type': 'end'})));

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
    } catch (e) {
      Get.log('Error logging history: $e');
    }
  }
}
