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

    try {
      final historyService = Get.find<HistoryService>();
      final historyId = _incomingTransferId ?? const Uuid().v4();
      await historyService.addEntry(TransferHistoryTableCompanion.insert(
        id: historyId,
        fileName: _incomingFileName ?? 'unknown',
        fileSize: _expectedSize,
        userOrDeviceName: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
        isSender: false,
        timestamp: DateTime.now(),
        status: status,
        filePath: d.Value<String?>(savedPath),
      ));
      if (Get.isRegistered<TransferHistoryMetadataService>()) {
        final metadata = Get.find<TransferHistoryMetadataService>();
        metadata.attachToHistory(
          historyId,
          transferId: _incomingTransferId,
          savedPath: savedPath,
          completedAt: DateTime.now(),
          status: status,
          fallback: TransferHistoryMetadata(
            historyId: historyId,
            transferId: _incomingTransferId,
            routeType: metadata.routeTypeForWebRtc(currentConnectionRoute),
            encrypted: true,
            verificationState: checksumState,
            senderLabel: _remoteDisplayName ?? _remoteDeviceId ?? 'Unknown',
            receiverLabel: 'This device',
            savedPath: savedPath,
            completedAt: DateTime.now(),
            status: status,
          ),
        );
      }
      if (status == 'completed' &&
          savedPath != null &&
          receivePrefs.autoOpenOnReceive) {
        await HistoryFileActionsService().openPath(savedPath);
      }
      _logTransferState('receive_history_written',
          transferId: _incomingTransferId,
          data: {
            'path': savedPath,
            'status': status,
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

  Future<bool> _verifyIncomingChecksum(
    String filePath, {
    String? expectedSha256,
  }) async {
    if (expectedSha256 == null || expectedSha256.isEmpty) {
      return true;
    }
    final actualSha256 = await TransferChecksum.sha256ForFilePath(filePath);
    return actualSha256 == expectedSha256;
  }
}
