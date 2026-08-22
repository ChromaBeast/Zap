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
    final session = transferSessionId == null
        ? _session
        : _existingSessionForTransfer(transferSessionId);
    if (session == null) return;
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    String? savedPath;
    var status = 'completed';
    String? detail;
    var checksumState = TransferVerificationState.none;
    session.incomingFinalizeStartedAt = DateTime.now();
    _logTransferState('receive_finalize_started',
        transferId: session.incomingTransferId,
        data: {
          'fileName': session.incomingFileName,
          'receivedBytes': session.receivedBytes,
          'expectedBytes': session.expectedSize,
          'compressed': session.isCompressed,
          if (session.incomingFirstByteAt != null)
            'elapsedMs': session.incomingFinalizeStartedAt!
                .difference(session.incomingFirstByteAt!)
                .inMilliseconds,
        });

    if (kIsWeb) {
      final finalData = session.isCompressed
          ? CompressionUtils.decompress(session.webReceivedChunks)
          : session.webReceivedChunks;
      WebFileSaver.saveFile(finalData, session.incomingFileName ?? 'file');
      session.webReceivedChunks.clear();
      session.fileSink = null;
      for (final listener in List.of(_fileReceivedListeners)) {
        listener(session.incomingTransferId ?? '', 'Browser Downloads');
      }
      savedPath = 'Browser Downloads';
      _logTransferState('receive_finalize_web_saved',
          transferId: session.incomingTransferId,
          data: {
            'path': savedPath,
          });
    } else {
      final sink = session.fileSink;
      if (sink is RandomAccessFile) {
        await sink.flush();
        await sink.close();
      } else if (sink is IOSink) {
        await sink.flush();
        await sink.close();
      }
      session.fileSink = null;
      final resolution = await _resolveIncomingReceiveResolution(
        this,
        session: session,
      );
      session.incomingTempPath = resolution.tempPath;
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
              transferId: session.incomingTransferId,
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

          if (session.isCompressed) {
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
            precomputedSha256: await _finishIncomingDigest(session),
          );
          if (!verified) {
            status = 'failed';
            detail = 'Checksum verification failed after saving.';
            checksumState = TransferVerificationState.failed;
            if (await finalFile.exists()) {
              await finalFile.delete();
            }
            _logTransferState('receive_finalize_checksum_failed',
                transferId: session.incomingTransferId,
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
              listener(session.incomingTransferId ?? '', finalFile.path);
            }
            _logTransferState('receive_finalize_saved',
                transferId: session.incomingTransferId,
                data: {
                  'path': finalFile.path,
                  'decompressed': session.isCompressed,
                  'verified': resolution.expectedSha256 != null,
                  if (session.incomingFinalizeStartedAt != null)
                    'finalizeElapsedMs': DateTime.now()
                        .difference(session.incomingFinalizeStartedAt!)
                        .inMilliseconds,
                });
          }
        }
      } catch (e) {
        Zap.log('Error moving file to destination: $e');
        savedPath = tempFile.path;
        status = 'failed';
        detail = 'Recipient could not save the file.';
        _logTransferState('receive_finalize_failed',
            transferId: session.incomingTransferId,
            data: {
              'path': tempFile.path,
              'error': e.toString(),
            });
      } finally {
        receivePrefs.completeTransfer(session.incomingTransferId);
      }
    }

    final transferId = session.incomingTransferId;
    final finalization = transferId == null || transferId.isEmpty
        ? null
        : WebRTCTransferFinalization(
            transferId: transferId,
            status: status,
            path: savedPath,
            detail: detail,
          );
    if (finalization != null) {
      if (session.dataChannel?.state ==
          RTCDataChannelState.RTCDataChannelOpen) {
        session.dataChannel!.send(
          RTCDataChannelMessage(jsonEncode(finalization.toMessage())),
        );
        _logTransferState('receive_finalized_sent',
            transferId: finalization.transferId,
            data: {
              'status': finalization.status,
              if (finalization.detail != null) 'detail': finalization.detail,
              if (finalization.actor != null) 'actor': finalization.actor,
              if (finalization.reason != null) 'reason': finalization.reason,
            });
      } else {
        _logTransferState('receive_finalized_send_skipped',
            transferId: finalization.transferId,
            data: {
              'status': finalization.status,
              'channelState': session.dataChannel?.state.toString(),
            });
      }
    }

    await _recordIncomingTransferHistory(
      receivePrefs: receivePrefs,
      savedPath: savedPath,
      status: status,
      checksumState: checksumState,
      session: session,
    );
    if (finalization != null) {
      for (final listener in List.of(_transferFinalizedListeners)) {
        listener(finalization);
      }
    }
    session.isCompressed = false;
    session.incomingTempPath = null;
    session.incomingFirstByteAt = null;
    session.incomingFinalizeStartedAt = null;
    session.outgoingFirstByteAt = null;
    session.outgoingStartedAt = null;
    session.bufferedIncomingChunks.clear();
    session.decryptedWriteBuffer.clear();
    // No-op when the digest was already consumed above; this covers the skipped,
    // failed and web paths, which never ask for its value.
    session.incomingDigest?.dispose();
    session.incomingDigest = null;
    _resetAppLayerCrypto(session, transferId: transferId);
  }
}
