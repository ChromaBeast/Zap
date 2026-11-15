part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceive on LanDirectTransportService {
  Future<void> _handleIncomingSocket(Socket socket) async {
    socket.setOption(SocketOption.tcpNoDelay, true);
    final reader = _SocketReader(socket);
    try {
      final hello = await reader.readFrame(
        timeout: LanDirectTransportService._frameTimeout,
      );
      final helloVersion = (hello['version'] as num?)?.toInt() ?? 0;
      final offered = (hello['maxVersion'] as num?)?.toInt() ?? helloVersion;
      if (hello.type != 'hello' ||
          helloVersion < LanDirectTransportService._helloVersion ||
          helloVersion > LanDirectTransportService._protocolVersion ||
          hello['targetDeviceId'] != _deviceService.currentDeviceId) {
        await _writeFrame(socket, {
          'accepted': false,
          'senderDeviceId': _deviceService.currentDeviceId,
          'reason': 'invalid_lan_handshake',
        });
        return;
      }
      final admission = TransferAdmissionService.resolve().evaluateIncoming(
        senderUid: hello['senderUid'] as String?,
        recipientUid: _authService.currentUser?.uid,
        targetDeviceId: hello['targetDeviceId'] as String?,
        currentDeviceId: _deviceService.currentDeviceId,
      );
      if (!admission.shouldAutoAccept) {
        await _writeFrame(socket, {
          'accepted': false,
          'senderDeviceId': _deviceService.currentDeviceId,
          'reason': admission.reason,
        });
        return;
      }
      final queuePosition = _incomingQueuePosition();
      await _writeFrame(socket, {
        'accepted': true,
        'senderDeviceId': _deviceService.currentDeviceId,
        'version': (offered > helloVersion ? offered : helloVersion)
            .clamp(helloVersion, LanDirectTransportService._protocolVersion),
        if (queuePosition > 0) 'queuePosition': queuePosition,
      });

      await _acquireIncomingSlot();
      try {
        while (true) {
          final frame = await reader.readFrame(
            timeout: const Duration(minutes: 10),
          );
          if (frame['type'] == 'batch_complete') break;
          if (frame['type'] != 'file_offer') break;
          await _receiveFile(
            socket,
            reader,
            frame,
            senderDeviceId: hello['senderDeviceId'] as String?,
          );
        }
      } finally {
        _releaseIncomingSlot();
      }
    } catch (error) {
      Zap.log('LanDirectTransport: incoming socket failed: $error');
    } finally {
      reader.close();
      await socket.flush();
      await socket.close();
    }
  }

  Future<void> _receiveFile(
    Socket socket,
    _SocketReader reader,
    LanSocketFrame frame, {
    String? senderDeviceId,
  }) async {
    final senderLabel = senderDeviceId ?? 'My Device';
    final transferId = frame.transferId ?? const Uuid().v4();
    _activeSockets[transferId] = socket;
    try {
      final fileName = frame.fileName ?? 'Incoming file';
      if ((frame.raw['fileSize'] as num? ?? frame.raw['size'] as num? ?? 0) <=
          65536) {
        TransportTransferSupport.stageContent(
          transferId,
          frame.raw['contentKind'],
        );
      }
      final relativePath = frame.raw['relativePath'] as String?;
      final size = (frame.raw['size'] as num?)?.toInt() ?? frame.fileSize ?? 0;
      var expectedSha256 = frame.raw['sha256'] as String?;
      // v2 senders hash while sending and deliver the digest after the bytes.
      final trailerHash = frame.raw['hash'] == 'trailer';
      final prefs = Zap.find<ReceivePreferencesService>();
      final destination = await prefs.initialDirectory();
      final storage = await Zap.find<StorageHealthService>()
          .checkIncomingCapacity(directoryPath: destination, bytesNeeded: size);
      if (!storage.writable || !storage.enoughSpace) {
        await _writeFrame(socket, {
          'action': 'reject',
          'reason': 'REJECT_NO_SPACE',
          'detail': 'Insufficient storage capacity.',
        });
        return;
      }
      final resolved = await _resolveIncomingPaths(
        destinationDirectory: destination,
        transferId: transferId,
        fileName: fileName,
        relativePath: relativePath,
        duplicatePolicy: prefs.duplicatePolicy,
      );
      if (resolved.skip) {
        await _writeFrame(socket, {
          'action': 'skip',
          'detail': 'Skipped because the file already exists.',
        });
        await _completeReceive(
          transferId: transferId,
          fileName: fileName,
          fileSize: size,
          savedPath: resolved.finalPath,
          status: 'skipped',
          senderLabel: senderLabel,
        );
        return;
      }
      // Sender transfer IDs are fresh per attempt (`lan_<micros>_<index>`) and
      // partials are discarded on failure, so every receive starts at byte 0.
      // `offset` stays in the frame for wire compatibility with older senders.
      final tempFile = File(resolved.tempPath);
      _putTransfer(
        ActiveTransfer(
          routeLabel: 'LAN Direct',
          id: transferId,
          fileName: fileName,
          status: 'Receiving over local network…',
          progress: 0,
          isDownload: true,
          phase: TransferUiPhase.transferring,
          detail: AppCopy.text('uid740be84'),
        ),
      );
      await _notifyStart(transferId, fileName, true, 'Route: LAN socket');
      await _writeFrame(socket, {'action': 'receive', 'offset': 0});
      final startedAt = DateTime.now();
      final digest =
          trailerHash || (expectedSha256 != null && expectedSha256.isNotEmpty)
              ? StreamingFileDigest()
              : null;
      var written = 0;
      var lastProgressMs = DateTime.now().millisecondsSinceEpoch;
      RandomAccessFile? output;
      try {
        // Opened inside the try so an unwritable destination still fails the
        // card instead of leaving it "Receiving…".
        output = await _openReceiveFile(tempFile);
        while (written < size) {
          final remaining = size - written;
          final readSize = remaining < LanDirectTransportService._chunkSize
              ? remaining
              : LanDirectTransportService._chunkSize;
          final chunk = await reader.readBytes(
            readSize,
            timeout: const Duration(seconds: 30),
          );
          if (chunk.isEmpty) {
            throw StateError('Socket closed before all bytes were received.');
          }
          await digest?.add(chunk);
          await output.writeFrom(chunk);
          written += chunk.length;
          final nowMs = DateTime.now().millisecondsSinceEpoch;
          if (written >= size || nowMs - lastProgressMs >= 100) {
            lastProgressMs = nowMs;
            await _updateProgress(
              transferId: transferId,
              fileName: fileName,
              isDownload: true,
              bytesDone: written,
              bytesTotal: size,
              startedAt: startedAt,
            );
          }
        }
        if (trailerHash) {
          final trailer = await reader.readFrame(
            timeout: LanDirectTransportService.resultTimeoutFor(size),
          );
          expectedSha256 = trailer['sha256'] as String?;
          if (trailer.type != 'file_trailer' ||
              expectedSha256 == null ||
              expectedSha256.isEmpty) {
            throw StateError('Sender did not supply a checksum.');
          }
        }
      } catch (error) {
        // A dropped socket mid-file must still end the card, history and
        // notification; otherwise it stays "Receiving…" forever.
        digest?.dispose();
        await output?.close();
        await _discardPartial(tempFile);
        await _failReceive(
          transferId: transferId,
          fileName: fileName,
          fileSize: size,
          detail: error.toString(),
          senderLabel: senderLabel,
        );
        rethrow;
      }
      await output.close();
      final String savedPath;
      try {
        savedPath = await _finalizeIncoming(
          resolved: resolved,
          expectedSha256: expectedSha256,
          actualSha256: await digest?.finish(),
        );
      } catch (error) {
        await _discardPartial(tempFile);
        await _failReceive(
          transferId: transferId,
          fileName: fileName,
          fileSize: size,
          detail: error.toString(),
          senderLabel: senderLabel,
        );
        await _writeFrame(socket, {
          'status': 'failed',
          'detail': error.toString(),
        });
        return;
      }
      // Acknowledge before history, notifications and auto-open so slow
      // post-processing cannot push the sender past its result timeout.
      await _writeFrame(socket, {
        'status': 'completed',
        'detail': 'Saved on this device over LAN.',
      });
      await _completeReceive(
        transferId: transferId,
        fileName: fileName,
        fileSize: size,
        savedPath: savedPath,
        status: 'completed',
        senderLabel: senderLabel,
      );
    } finally {
      _activeSockets.remove(transferId);
    }
  }
}
