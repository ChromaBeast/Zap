part of '../webrtc_manager.dart';

extension WebRTCTransferReceiverDisk on WebRTCManager {
  Future<bool> _saveVerifiedIncomingFile({
    required File tempFile,
    required File finalFile,
    required bool compressed,
    required DuplicateNamePolicy duplicatePolicy,
    required String? expectedSha256,
    required String? precomputedSha256,
    bool streamIntact = true,
  }) async {
    if (!streamIntact) return false;
    final stagedFile = File(
      '${finalFile.path}.zap-${DateTime.now().microsecondsSinceEpoch}.part',
    );
    final backupFile = File('${stagedFile.path}.backup');
    var destinationBackedUp = false;
    try {
      if (compressed) {
        await CompressionUtils.decompressStream(tempFile.openRead())
            .pipe(stagedFile.openWrite());
      }

      final preparedFile = compressed ? stagedFile : tempFile;
      final verified = await _verifyIncomingChecksum(
        preparedFile.path,
        expectedSha256: expectedSha256,
        precomputedSha256: precomputedSha256,
      );
      if (!verified) return false;

      if (await finalFile.exists()) {
        if (duplicatePolicy != DuplicateNamePolicy.replace) {
          throw FileSystemException(
            'Destination appeared while receiving the file',
            finalFile.path,
          );
        }
        await finalFile.rename(backupFile.path);
        destinationBackedUp = true;
      }

      try {
        await preparedFile.rename(finalFile.path);
      } catch (_) {
        if (destinationBackedUp && await backupFile.exists()) {
          await backupFile.rename(finalFile.path);
          destinationBackedUp = false;
        }
        rethrow;
      }

      if (destinationBackedUp && await backupFile.exists()) {
        try {
          await backupFile.delete();
        } catch (error) {
          Zap.log('Could not remove replaced-file backup: $error');
        }
      }
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (error) {
          Zap.log('Could not remove received temporary file: $error');
        }
      }
      return true;
    } finally {
      if (await stagedFile.exists()) await stagedFile.delete();
      if (destinationBackedUp &&
          await backupFile.exists() &&
          !await finalFile.exists()) {
        await backupFile.rename(finalFile.path);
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
      final result = await _saveBrowserDownload(session);
      // Browser download destinations are chosen outside the app. Keep history
      // and acknowledgements pathless rather than inventing a filesystem path.
      savedPath = null;
      status = result.saved ? 'completed' : 'failed';
      detail = result.saved
          ? null
          : result.verified
              ? 'Recipient could not start the browser download.'
              : 'The file failed integrity verification.';
      checksumState = !result.verified
          ? TransferVerificationState.failed
          : session.incomingSha256 == null
              ? TransferVerificationState.none
              : TransferVerificationState.verified;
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
      // The bytes are in the file opened at accept; the plan may have changed
      // since, and recomputing the path would orphan that file.
      final opened = session.incomingTempPath;
      final tempPath =
          opened != null && opened.isNotEmpty ? opened : resolution.tempPath;
      session.incomingTempPath = tempPath;
      final tempFile = File(tempPath);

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
          final saved = await _saveVerifiedIncomingFile(
            tempFile: tempFile,
            finalFile: finalFile,
            compressed: session.isCompressed,
            duplicatePolicy: resolution.duplicatePolicy,
            expectedSha256: resolution.expectedSha256,
            precomputedSha256: await _finishIncomingDigest(session),
            streamIntact: _closeIncomingInflater(session),
          );
          if (!saved) {
            status = 'failed';
            detail = 'The file failed integrity verification.';
            checksumState = TransferVerificationState.failed;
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
      unawaited(TransferPerformanceReportingService.reportTransfer(
        transferId: transferId ?? session.incomingTransferId ?? 'unknown',
        manager: this,
        fileSizeBytes: session.expectedSize,
        durationMs: session.incomingFirstByteAt == null
            ? null
            : DateTime.now()
                .difference(session.incomingFirstByteAt!)
                .inMilliseconds,
        isSender: false,
      ));
      for (final listener in List.of(_transferFinalizedListeners)) {
        listener(finalization);
      }
    }
    session.isCompressed = false;
    _resetIncomingStreamFeatures(session);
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
