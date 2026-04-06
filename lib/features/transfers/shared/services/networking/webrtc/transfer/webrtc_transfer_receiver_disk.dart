part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverDisk on WebRTCManager {
  Future<void> _moveOrCopyTempFile(File tempFile, File finalFile) async {
    if (tempFile.path == finalFile.path) return;

    try {
      await tempFile.rename(finalFile.path);
    } on FileSystemException {
      await tempFile.copy(finalFile.path);
      if (await tempFile.exists()) {
        await tempFile.delete();
      }
    }
  }

  Future<void> _finalizeFile({String? transferSessionId}) async {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    final receivePrefs = Get.find<ReceivePreferencesService>();
    String? savedPath;
    var status = 'completed';
    String? detail;
    var checksumState = TransferVerificationState.none;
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
      final resolution = await _resolveIncomingReceiveResolution(this);
      final tempFile = File(resolution.tempPath);

      try {
        final decision = await _resolveIncomingFinalizeDecision(resolution);
        if (decision.skipped) {
          if (await tempFile.exists()) {
            await tempFile.delete();
          }
          savedPath = decision.finalPath;
          status = 'skipped';
          detail = 'Skipped because the file already exists.';
          _logTransferState('receive_finalize_skipped',
              transferId: _incomingTransferId,
              data: {
                'path': savedPath,
              });
        } else {
          final finalFile = File(decision.finalPath);
          await finalFile.parent.create(recursive: true);
          if (resolution.duplicatePolicy == DuplicateNamePolicy.replace &&
              await finalFile.exists()) {
            await finalFile.delete();
          }

          if (_isCompressed) {
            final sink = finalFile.openWrite();
            await CompressionUtils.decompressStream(tempFile.openRead())
                .pipe(sink);
            if (await tempFile.exists()) {
              await tempFile.delete();
            }
          } else {
            await _moveOrCopyTempFile(tempFile, finalFile);
          }

          final verified = await _verifyIncomingChecksum(
            finalFile.path,
            expectedSha256: resolution.expectedSha256,
          );
          if (!verified) {
            status = 'failed';
            detail = 'Checksum verification failed after saving.';
            checksumState = TransferVerificationState.failed;
            if (await finalFile.exists()) {
              await finalFile.delete();
            }
            _logTransferState('receive_finalize_checksum_failed',
                transferId: _incomingTransferId,
                data: {
                  'path': finalFile.path,
                  'expectedSha256': resolution.expectedSha256,
                });
          } else {
            savedPath = finalFile.path;
            status = 'completed';
            checksumState = resolution.expectedSha256 == null
                ? TransferVerificationState.none
                : TransferVerificationState.verified;
            for (final listener in List.of(_fileReceivedListeners)) {
              listener(_incomingTransferId ?? '', finalFile.path);
            }
            _logTransferState('receive_finalize_saved',
                transferId: _incomingTransferId,
                data: {
                  'path': finalFile.path,
                  'decompressed': _isCompressed,
                  'verified': resolution.expectedSha256 != null,
                });
          }
        }
      } catch (e) {
        Get.log('Error moving file to destination: $e');
        savedPath = tempFile.path;
        status = 'failed';
        detail = 'Recipient could not save the file.';
        _logTransferState('receive_finalize_failed',
            transferId: _incomingTransferId,
            data: {
              'path': tempFile.path,
              'error': e.toString(),
            });
      } finally {
        receivePrefs.completeTransfer(_incomingTransferId);
      }
    }

    final transferId = _incomingTransferId;
    final finalization = transferId == null || transferId.isEmpty
        ? null
        : WebRTCTransferFinalization(
            transferId: transferId,
            status: status,
            path: savedPath,
            detail: detail,
          );
    if (finalization != null) {
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        _dataChannel!.send(
          RTCDataChannelMessage(jsonEncode(finalization.toMessage())),
        );
        _logTransferState('receive_finalized_sent',
            transferId: finalization.transferId,
            data: {
              'status': finalization.status,
              if (finalization.detail != null) 'detail': finalization.detail,
            });
      } else {
        _logTransferState('receive_finalized_send_skipped',
            transferId: finalization.transferId,
            data: {
              'status': finalization.status,
              'channelState': _dataChannel?.state.toString(),
            });
      }
    }

    await _recordIncomingTransferHistory(
      receivePrefs: receivePrefs,
      savedPath: savedPath,
      status: status,
      checksumState: checksumState,
    );
    if (finalization != null) {
      for (final listener in List.of(_transferFinalizedListeners)) {
        listener(finalization);
      }
    }
    _isCompressed = false;
    _bufferedIncomingChunks.clear();
  }
}
