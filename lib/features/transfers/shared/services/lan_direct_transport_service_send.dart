part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceSend on LanDirectTransportService {
  Future<bool> sendFilesToDevice(
    DeviceModel device,
    List<ShareableFile> files, {
    LanDiscoveredEndpoint? endpoint,
    bool silentFailure = false,
  }) async {
    if (!canAttemptDevice(device, sameAccount: true)) return false;
    final host = endpoint?.host ?? device.ipAddress;
    final port = endpoint?.port ?? device.lanDirectPort;
    if (host == null || host.isEmpty || port == null || port <= 0) {
      return false;
    }

    // Collect transfer IDs for this batch so failure scoping stays tight.
    final batchTransferIds = <String>{};

    // Pre-hash the first file concurrently with the socket connect so the
    // first transfer starts immediately without a blocking hash pass.
    final validFiles = [
      for (final f in files)
        if (f.path != null && f.path!.isNotEmpty) f,
    ];

    // checksumFutures[i] is the SHA-256 future for validFiles[i].
    // We kick off index 0 now; subsequent ones are started inside the loop.
    final checksumFutures = List<Future<String?>>.filled(
      validFiles.length,
      Future.value(null),
      growable: false,
    );
    if (validFiles.isNotEmpty) {
      checksumFutures[0] =
          TransferChecksum.sha256ForShareableFile(validFiles[0]);
    }

    final socket = await Socket.connect(
      host,
      port,
      timeout: const Duration(seconds: 4),
    );
    final reader = _SocketReader(socket);
    var started = false;
    try {
      await _writeFrame(socket, {
        'type': 'hello',
        'version': LanDirectTransportService._protocolVersion,
        'senderUid': _authService.currentUser?.uid,
        'senderDeviceId': _deviceService.currentDeviceId,
        'targetDeviceId': device.id,
      });
      final hello = await reader.readFrame(
          timeout: LanDirectTransportService._frameTimeout);
      if (hello['accepted'] != true) return false;
      if (hello['senderDeviceId'] != device.id) {
        throw StateError('Device ID mismatch. Connected to wrong device.');
      }

      for (var index = 0; index < validFiles.length; index += 1) {
        final file = validFiles[index];
        final transferId =
            'lan_${DateTime.now().microsecondsSinceEpoch}_$index';
        batchTransferIds.add(transferId);

        // Pipeline: start hashing the NEXT file now while we work on the
        // current one. By the time we need it, hashing will likely be done.
        if (index + 1 < validFiles.length) {
          checksumFutures[index + 1] =
              TransferChecksum.sha256ForShareableFile(validFiles[index + 1]);
        }

        _activeSockets[transferId] = socket;
        try {
          _putTransfer(ActiveTransfer(
            routeLabel: 'LAN Direct',
            id: transferId,
            fileName: file.name,
            status: 'Sending over local network...',
            progress: 0,
            isDownload: false,
            phase: TransferUiPhase.preparing,
            targetLabel: device.name,
            batchIndex: index + 1,
            batchCount: validFiles.length,
            detail: 'Route: LAN socket',
          ));
          started = true;
          await _notifyStart(
              transferId, file.name, false, 'Route: LAN socket');

          // Await the checksum that was started earlier (usually already done).
          final checksum = await checksumFutures[index];

          await _writeFrame(socket, {
            'type': 'file_offer',
            'transferId': transferId,
            'fileName': file.name,
            'relativePath': file.normalizedRelativePath,
            'size': file.size,
            'sha256': checksum,
          });
          final decision = await reader.readFrame(
              timeout: LanDirectTransportService._frameTimeout);
          final action = decision['action'] as String?;
          if (action == 'skip') {
            await _completeSend(
              transferId: transferId,
              file: file,
              targetLabel: device.name,
              status: 'skipped',
              detail: decision['detail'] as String? ??
                  'Skipped because the file already exists.',
            );
            continue;
          }
          if (action != 'receive') {
            final detailMsg = decision['detail'] as String? ??
                decision['reason'] as String? ??
                'Recipient rejected the direct LAN route.';
            await _failSend(
              transferId: transferId,
              file: file,
              targetLabel: device.name,
              detail: detailMsg,
            );
            throw StateError(detailMsg);
          }
          final offset = (decision['offset'] as num?)?.toInt() ?? 0;
          final startedAt = DateTime.now();
          await _sendFileBytesPipelined(
            socket: socket,
            filePath: file.path!,
            fileSize: file.size,
            offset: offset,
            transferId: transferId,
            fileName: file.name,
            startedAt: startedAt,
          );
          final result =
              await reader.readFrame(timeout: const Duration(minutes: 5));
          final status = result['status'] as String? ?? 'failed';
          final detail = result['detail'] as String?;
          if (status == 'completed' || status == 'skipped') {
            await _completeSend(
              transferId: transferId,
              file: file,
              targetLabel: device.name,
              status: status,
              detail: detail ??
                  (status == 'completed'
                      ? 'Saved on recipient device over LAN.'
                      : 'Skipped because the file already exists.'),
            );
          } else {
            final detailMsg = detail ?? 'Recipient could not save the file.';
            await _failSend(
              transferId: transferId,
              file: file,
              targetLabel: device.name,
              detail: detailMsg,
            );
            throw StateError(detailMsg);
          }
        } finally {
          _activeSockets.remove(transferId);
        }
      }
      await _writeFrame(socket, const {'type': 'batch_complete'});
      return started;
    } catch (error) {
      Zap.log('LanDirectTransport: sendFilesToDevice failed: $error');
      if (!silentFailure && started) {
        // Only mark transfers that belong to THIS batch as failed.
        for (final item in activeTransfers
            .where((t) => batchTransferIds.contains(t.id))
            .toList()) {
          if (item.phase != TransferUiPhase.completed) {
            _putTransfer(item.copyWith(
              status: 'Failed',
              phase: TransferUiPhase.failed,
              detail: 'LAN transfer failed: $error',
            ));
          }
        }
      }
      rethrow;
    } finally {
      reader.close();
      await socket.flush();
      await socket.close();
    }
  }

  Future<void> _sendFileBytesPipelined({
    required Socket socket,
    required String filePath,
    required int fileSize,
    required int offset,
    required String transferId,
    required String fileName,
    required DateTime startedAt,
  }) async {
    final file = File(filePath);
    final reader = await file.open();
    var chunkSize = LanDirectTransportService._defaultChunkSize;
    var sent = offset;
    // Throttle: track when we last updated progress to avoid per-chunk async stalls.
    var lastProgressMs = DateTime.now().millisecondsSinceEpoch;

    try {
      await reader.setPosition(offset);
      while (sent < fileSize) {
        final remaining = fileSize - sent;
        final readSize = remaining < chunkSize ? remaining : chunkSize;
        final chunk = await reader.read(readSize);
        if (chunk.isEmpty) {
          throw StateError('File ended before all bytes were sent.');
        }

        // Queue chunk into the kernel TCP buffer without flushing — the OS
        // handles pacing. No flush or yield inside the hot loop.
        socket.add(chunk);
        sent += chunk.length;

        // Only update progress at most every 100 ms (or on final byte) to avoid
        // serialising every chunk write through the notification system.
        final nowMs = DateTime.now().millisecondsSinceEpoch;
        if (sent >= fileSize || nowMs - lastProgressMs >= 100) {
          lastProgressMs = nowMs;
          final snapshot = await _updateProgress(
            transferId: transferId,
            fileName: fileName,
            isDownload: false,
            bytesDone: sent,
            bytesTotal: fileSize,
            startedAt: startedAt,
          );
          if (snapshot.currentSpeedBps >
              LanDirectTransportService._throughputUpgradeThresholdBps) {
            chunkSize = LanDirectTransportService._fastChunkSize;
          }
        }
      }

      // Single flush at end — ensures all buffered data reaches the OS.
      await socket.flush();
    } finally {
      await reader.close();
    }
  }
}

