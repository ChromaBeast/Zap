part of '../webrtc_manager.dart';

extension WebRTCTransferReceiver on WebRTCManager {
  Future<void> _handleIncomingMetadata(
    IncomingTransferMetadata metadata, {
    String? transferSessionId,
  }) async {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    _incomingFileName = TransferStringUtils.sanitizeFilename(metadata.fileName);
    _incomingRelativePath = metadata.relativePath;
    _incomingSha256 = metadata.sha256;
    _expectedSize = metadata.size;
    _incomingTransferId = metadata.transferId;
    _isCompressed = metadata.compressed;
    _receivedBytes = 0;
    _endSignalPending = false;
    _logTransferState('receive_metadata',
        transferId: _incomingTransferId,
        data: {
          'fileName': _incomingFileName,
          'fileSize': _expectedSize,
          'compressed': _isCompressed,
        });

    if (_expectedSize > _maxFileSizeBytes) {
      Get.log(
          'WebRTC: Rejecting transfer because size $_expectedSize exceeds cap $_maxFileSizeBytes');
      _logTransferState('receive_rejected_size_limit',
          transferId: _incomingTransferId,
          data: {
            'fileSize': _expectedSize,
          });
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        _dataChannel!
            .send(RTCDataChannelMessage(jsonEncode({'type': 'reject'})));
      }
      _incomingFileName = null;
      _expectedSize = 0;
      _bufferedIncomingChunks.clear();
      return;
    }

    int partialSize = 0;
    if (!kIsWeb) {
      try {
        final resolution = await _resolveIncomingReceiveResolution(this);
        final file = File(resolution.tempPath);
        if (await file.exists()) {
          partialSize = await file.length();
          if (partialSize > _expectedSize) {
            partialSize = 0;
          } else if (partialSize == _expectedSize) {
            partialSize = 0;
          }
        }
      } catch (e) {
        partialSize = 0;
      }
    }
    _receivedBytes = partialSize;
    if (_receivedBytes > 0 &&
        _expectedSize > 0 &&
        _incomingTransferId != null) {
      for (final listener in List.of(_resumeListeners)) {
        listener(_incomingTransferId!, _receivedBytes, _expectedSize);
      }
      Get.log(
          'WebRTC: Resuming transfer at $_receivedBytes / $_expectedSize bytes');
      _logTransferState('receive_resume_detected',
          transferId: _incomingTransferId,
          data: {
            'receivedBytes': _receivedBytes,
            'expectedBytes': _expectedSize,
          });
    }

    Get.log('Incoming file: $_incomingFileName (compressed: $_isCompressed)');

    if (_isInitiator || _autoAcceptRemaining > 0) {
      if (_autoAcceptRemaining > 0) {
        _autoAcceptRemaining -= 1;
      }
      Get.log('Auto-accepting requested file (pre-authorized)');
      _logTransferState('receive_auto_accept', transferId: _incomingTransferId);
      acceptIncomingTransfer(transferSessionId: transferSessionId);
      return;
    }

    try {
      if (Get.isRegistered<NotificationService>()) {
        final notificationService = Get.find<NotificationService>();
        final transferId = _incomingTransferId;
        if (transferId != null && _incomingFileName != null) {
          notificationService.showTransferStartedNotification(
            transferId: transferId,
            fileName: _incomingFileName!,
            isDownload: true,
          );
        } else {
          notificationService.showTransferNotification(
            title: 'Incoming Transfer',
            body: '$_incomingFileName is being shared with you',
          );
        }
      }
    } catch (e) {
      Get.log('Error showing local notification: $e');
      _logTransferState('receive_notification_failed',
          transferId: _incomingTransferId,
          data: {
            'error': e.toString(),
          });
    }

    if (_incomingTransferId != null) {
      final request = IncomingTransferRequest(
        fileName: _incomingFileName ?? '',
        deviceId: _remoteDeviceId ?? 'Unknown',
        size: _expectedSize,
        transferId: _incomingTransferId!,
        remoteUserId: _remoteUserId,
        relativePath: metadata.relativePath,
        sha256: metadata.sha256,
      );
      if (!_dispatchIncomingRequest(request)) {
        Get.log('WebRTC: No listener for incoming request, buffering...');
        _bufferedIncomingRequest = request;
        _logTransferState('receive_request_buffered',
            transferId: _incomingTransferId);
      } else {
        _logTransferState('receive_request_dispatched',
            transferId: _incomingTransferId);
      }
    }
  }

  void _handleIncomingChunk(
    Uint8List chunk, {
    String? transferSessionId,
    bool finalizeIfReady = true,
  }) {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    if (_fileSink == null) return;

    if (kIsWeb) {
      _webReceivedChunks.addAll(chunk);
    } else {
      (_fileSink as IOSink).add(chunk);
    }

    _receivedBytes += chunk.length;
    if (_expectedSize > 0 && _incomingTransferId != null) {
      final progress = _receivedBytes / _expectedSize;
      for (final listener in List.of(_progressListeners)) {
        listener(_incomingTransferId!, progress);
      }
      if (_receivedBytes == _expectedSize ||
          _receivedBytes == chunk.length ||
          progress >= 0.25 &&
              (_receivedBytes - chunk.length) / _expectedSize < 0.25 ||
          progress >= 0.50 &&
              (_receivedBytes - chunk.length) / _expectedSize < 0.50 ||
          progress >= 0.75 &&
              (_receivedBytes - chunk.length) / _expectedSize < 0.75) {
        _logTransferState('receive_progress',
            transferId: _incomingTransferId,
            data: {
              'receivedBytes': _receivedBytes,
              'expectedBytes': _expectedSize,
            });
      }
    }

    if (finalizeIfReady &&
        _endSignalPending &&
        _receivedBytes >= _expectedSize) {
      unawaited(_finalizeIncomingTransferIfReady(
        transferSessionId: transferSessionId,
      ));
    }
  }

  void _flushBufferedIncomingChunks({String? transferSessionId}) {
    if (_bufferedIncomingChunks.isEmpty) return;

    final bufferedChunks = List<Uint8List>.from(_bufferedIncomingChunks);
    _bufferedIncomingChunks.clear();
    _logTransferState('receive_buffered_chunks_flushed',
        transferId: _incomingTransferId,
        data: {
          'chunkCount': bufferedChunks.length,
        });

    for (final chunk in bufferedChunks) {
      _handleIncomingChunk(
        chunk,
        transferSessionId: transferSessionId,
        finalizeIfReady: false,
      );
    }

    unawaited(_finalizeIncomingTransferIfReady(
      transferSessionId: transferSessionId,
    ));
  }

  bool _incomingTransferReadyToFinalize() {
    return _fileSink != null &&
        _incomingTransferId != null &&
        _endSignalPending &&
        (_expectedSize == 0
            ? _receivedBytes == 0
            : _receivedBytes >= _expectedSize);
  }

  Future<void> _finalizeIncomingTransferIfReady({
    String? transferSessionId,
  }) async {
    if (!_incomingTransferReadyToFinalize()) return;

    _endSignalPending = false;
    Get.log('WebRTC: All bytes received and end signal pending, finalizing');
    _logTransferState('receive_finalize_after_deferred_end',
        transferId: _incomingTransferId);
    await _finalizeFile(transferSessionId: transferSessionId);
  }
}
