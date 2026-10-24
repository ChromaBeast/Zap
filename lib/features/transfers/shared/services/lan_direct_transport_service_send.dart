part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceSend on LanDirectTransportService {
  Future<bool> sendFilesToDevice(
    DeviceModel device,
    List<ShareableFile> files, {
    LanDiscoveredEndpoint? endpoint,
    bool silentFailure = false,
    Duration connectTimeout = const Duration(seconds: 4),
    PreparedLanConnection? preparedConnection,
  }) async {
    if (preparedConnection != null &&
        preparedConnection.deviceId != device.id) {
      throw StateError('Prepared LAN connection targets another device.');
    }

    // Collect transfer IDs for this batch so failure scoping stays tight.
    final batchTransferIds = <String>{};

    // Pre-hash the first file concurrently with the socket connect so the
    // first transfer starts immediately without a blocking hash pass.
    final validFiles = [
      for (final f in files)
        if (f.path != null && f.path!.isNotEmpty) f,
    ];
    final checksumErrors = <int, Object>{};
    Future<String?> startChecksum(int index) async {
      try {
        return await TransferChecksum.sha256ForShareableFile(validFiles[index]);
      } catch (error) {
        checksumErrors[index] = error;
        return null;
      }
    }

    // checksumFutures[i] is the SHA-256 future for validFiles[i].
    // We kick off index 0 now; subsequent ones are started inside the loop.
    final checksumFutures = List<Future<String?>>.filled(
      validFiles.length,
      Future.value(null),
      growable: false,
    );
    if (validFiles.isNotEmpty) {
      checksumFutures[0] = startChecksum(0);
    }

    final prepared = preparedConnection ??
        await prepareDeviceConnection(
          device,
          endpoint: endpoint,
          connectTimeout: connectTimeout,
        );
    if (prepared == null) return false;
    final socket = prepared.socket;
    final reader = prepared._reader;
    var started = false;
    try {
      for (var index = 0; index < validFiles.length; index += 1) {
        final file = validFiles[index];
        final transferId =
            'lan_${DateTime.now().microsecondsSinceEpoch}_$index';
        batchTransferIds.add(transferId);

        // Pipeline: start hashing the NEXT file now while we work on the
        // current one. By the time we need it, hashing will likely be done.
        if (index + 1 < validFiles.length) {
          checksumFutures[index + 1] = startChecksum(index + 1);
        }

        _activeSockets[transferId] = socket;
        TransportTransferSupport.stageContent(transferId, file.contentKind);
        try {
          _putTransfer(ActiveTransfer(
            routeLabel: 'LAN Direct',
            id: transferId,
            fileName: file.name,
            status: 'Sending over local network…',
            progress: 0,
            isDownload: false,
            phase: TransferUiPhase.preparing,
            targetLabel: device.name,
            batchIndex: index + 1,
            batchCount: validFiles.length,
            detail: AppCopy.text('uid740be84'),
          ));
          started = true;
          await _notifyStart(transferId, file.name, false, 'Route: LAN socket');

          // Await the checksum that was started earlier (usually already done).
          final checksum = await checksumFutures[index];
          if (checksumErrors.containsKey(index)) {
            throw checksumErrors[index]!;
          }

          await _writeFrame(socket, {
            'type': 'file_offer',
            'transferId': transferId,
            'fileName': file.name,
            'relativePath': file.normalizedRelativePath,
            if (file.contentKind != ShareContentKind.file)
              'contentKind': file.contentKind.name,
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
              detail: decision[AppCopy.text('ui60345894')] as String? ??
                  AppCopy.text('uif9663874'),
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
                  (status == "completed"
                      ? AppCopy.text('ui2b5d3fd5')
                      : AppCopy.text('uif9663874')),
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
              detail: AppCopy.text('ui32ab404a', [(error).toString()]),
            ));
          }
        }
      }
      if (started) throw LanDirectTransferStartedException(error);
      rethrow;
    } finally {
      try {
        await prepared.dispose();
      } catch (error) {
        if (started) throw LanDirectTransferStartedException(error);
        rethrow;
      }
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
