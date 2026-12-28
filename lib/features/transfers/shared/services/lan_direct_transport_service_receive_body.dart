part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceiveBody on LanDirectTransportService {
  /// Reads [plan]'s bytes from its offset into the temp file. With
  /// [readTrailer] it then reads the `file_trailer` digest. On any failure the
  /// card is ended and the error rethrown, since the socket is no longer at a
  /// frame boundary.
  Future<void> _receiveBody(
    _SocketReader reader,
    _IncomingPlan plan, {
    required bool readTrailer,
  }) async {
    final size = plan.size;
    final tempFile = File(plan.resolved!.tempPath);
    // A resumed file's prefix was never seen here, so it is verified by
    // reading the finished file instead.
    final hashing = plan.trailerHash ||
        (plan.expectedSha256 != null && plan.expectedSha256!.isNotEmpty);
    final digest = hashing && plan.offset == 0 ? StreamingFileDigest() : null;
    final startedAt = DateTime.now();
    var written = plan.offset;
    var lastProgressMs = DateTime.now().millisecondsSinceEpoch;
    RandomAccessFile? output;
    final writer = _claimPartialWriter(tempFile.path, reader);
    try {
      // Opened inside the try so an unwritable destination still fails the
      // card instead of leaving it "Receiving…".
      output = await _openReceiveFile(tempFile, append: plan.offset > 0);
      while (written < size) {
        final remaining = size - written;
        final chunk = await reader.readBytes(
          remaining < LanDirectTransportService._chunkSize
              ? remaining
              : LanDirectTransportService._chunkSize,
          timeout: const Duration(seconds: 30),
        );
        if (writer.stopped) {
          throw StateError('A newer attempt took over this file.');
        }
        await digest?.add(chunk);
        await output.writeFrom(chunk);
        written += chunk.length;
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        if (written >= size || nowMs - lastProgressMs >= 100) {
          lastProgressMs = nowMs;
          await _updateProgress(
            transferId: plan.transferId,
            fileName: plan.fileName,
            isDownload: true,
            bytesDone: written - plan.offset,
            bytesTotal: size - plan.offset,
            startedAt: startedAt,
          );
        }
      }
      await output.close();
      output = null;
      plan.actualSha256 = await digest?.finish();
      if (readTrailer) {
        final trailer = await reader.readFrame(
          timeout: LanDirectTransportService.resultTimeoutFor(size),
        );
        _takeTrailerDigest(
            plan, trailer.type == 'file_trailer', trailer['sha256']);
      }
    } catch (error) {
      // A dropped socket mid-file must still end the card, history and
      // notification; otherwise it stays "Receiving…" forever.
      digest?.dispose();
      await output?.close();
      await _abandonIncoming(plan, error);
      rethrow;
    } finally {
      _releasePartialWriter(tempFile.path, writer);
    }
  }

  void _takeTrailerDigest(_IncomingPlan plan, bool validFrame, Object? value) {
    if (!validFrame || value is! String || value.isEmpty) {
      throw StateError('Sender did not supply a checksum.');
    }
    plan.expectedSha256 = value;
  }

  /// Verifies and moves [plan]'s temp file into place. Returns the saved path,
  /// or null after ending the card as failed (the partial is discarded: its
  /// bytes are known to be wrong). Nothing is saved once [socket] was ended by
  /// sign-out or a key change, even when all of its bytes had arrived.
  Future<String?> _verifyIncoming(_IncomingPlan plan, Socket socket) async {
    try {
      // Hashed before the check below, so nothing slow follows it.
      if (plan.expectedSha256?.isNotEmpty ?? false) {
        plan.actualSha256 ??=
            await TransferChecksum.sha256ForFilePath(plan.resolved!.tempPath);
      }
      if (!_incomingSockets.contains(socket)) {
        throw StateError('The connection was ended on this device.');
      }
      return await _finalizeIncoming(
        resolved: plan.resolved!,
        expectedSha256: plan.expectedSha256,
        actualSha256: plan.actualSha256,
      );
    } catch (error) {
      plan.detail = error.toString();
      await _abandonIncoming(plan, error, keepPartial: false);
      return null;
    }
  }

  Future<void> _completeIncoming(_IncomingPlan plan, String savedPath,
      {required String status}) {
    return _completeReceive(
      transferId: plan.transferId,
      fileName: plan.fileName,
      fileSize: plan.size,
      savedPath: savedPath,
      status: status,
      senderLabel: plan.senderLabel,
    );
  }
}
