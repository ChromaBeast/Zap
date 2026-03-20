part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverDisk on WebRTCManager {
  Future<void> _finalizeFile({String? transferSessionId}) async {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    String? savedPath;
    _logTransferState('receive_finalize_started',
        transferId: _incomingTransferId,
        data: {
          'fileName': _incomingFileName,
          'receivedBytes': _receivedBytes,
          'expectedBytes': _expectedSize,
          'compressed': _isCompressed,
        });

    if (kIsWeb) {
      final finalData = _isCompressed
          ? CompressionUtils.decompress(_webReceivedChunks)
          : _webReceivedChunks;
      WebFileSaver.saveFile(finalData, _incomingFileName ?? 'file');
      _webReceivedChunks.clear();
      for (final listener in List.of(_fileReceivedListeners)) {
        listener(_incomingTransferId ?? '', 'Browser Downloads');
      }
      savedPath = 'Browser Downloads';
      _logTransferState('receive_finalize_web_saved',
          transferId: _incomingTransferId,
          data: {
            'path': savedPath,
          });
    } else {
      final sink = _fileSink as IOSink?;
      await sink?.flush();
      await sink?.close();
      _fileSink = null;

      final finalDir = await getDownloadDirectory();
      final tempPath = '${finalDir.path}/incoming_$_incomingFileName';

      final finalPath = '${finalDir.path}/$_incomingFileName';

      try {
        if (_isCompressed) {
          final compressedFile = File(tempPath);
          final compressedBytes = await compressedFile.readAsBytes();
          final decompressedBytes =
              CompressionUtils.decompress(compressedBytes);

          await File(finalPath).writeAsBytes(decompressedBytes);
          await compressedFile.delete();
          for (final listener in List.of(_fileReceivedListeners)) {
            listener(_incomingTransferId ?? '', finalPath);
          }
          savedPath = finalPath;
          _logTransferState('receive_finalize_saved',
              transferId: _incomingTransferId,
              data: {
                'path': finalPath,
                'decompressed': true,
              });
        } else {
          final tempFile = File(tempPath);
          await tempFile.copy(finalPath);
          await tempFile.delete();
          for (final listener in List.of(_fileReceivedListeners)) {
            listener(_incomingTransferId ?? '', finalPath);
          }
          savedPath = finalPath;
          _logTransferState('receive_finalize_saved',
              transferId: _incomingTransferId,
              data: {
                'path': finalPath,
                'decompressed': false,
              });
        }
      } catch (e) {
        Get.log('Error moving file to downloads: $e');
        for (final listener in List.of(_fileReceivedListeners)) {
          listener(_incomingTransferId ?? '', tempPath);
        }
        savedPath = tempPath;
        _logTransferState('receive_finalize_fallback_path',
            transferId: _incomingTransferId,
            data: {
              'path': tempPath,
              'error': e.toString(),
            });
      }
    }

    try {
      final historyService = Get.find<HistoryService>();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: const Uuid().v4(),
        fileName: _incomingFileName ?? 'unknown',
        fileSize: _expectedSize,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: false,
        timestamp: DateTime.now(),
        status: 'completed',
        filePath: d.Value<String?>(savedPath),
      ));
      _logTransferState('receive_history_written',
          transferId: _incomingTransferId,
          data: {
            'path': savedPath,
          });
    } catch (e) {
      Get.log('Error logging history: $e');
      _logTransferState('receive_history_failed',
          transferId: _incomingTransferId,
          data: {
            'error': e.toString(),
          });
    }

    _isCompressed = false;
  }
}
