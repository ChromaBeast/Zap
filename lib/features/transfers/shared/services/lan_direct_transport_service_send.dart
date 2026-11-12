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
    if (validFiles.length != files.length) {
      // Path-less files (content URIs, web bytes) cannot be streamed from disk.
      // Decline the whole batch before anything starts so another transport
      // can carry it instead of silently dropping files.
      await preparedConnection?.dispose();
      return false;
    }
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

          await prepared.guard(_writeFrame(socket, {
            'type': 'file_offer',
            'transferId': transferId,
            'fileName': file.name,
            'relativePath': file.normalizedRelativePath,
            if (file.contentKind != ShareContentKind.file)
              'contentKind': file.contentKind.name,
            'size': file.size,
            'sha256': checksum,
          }));
          final decision = await reader.readFrame(
              timeout: LanDirectTransportService._frameTimeout);
          final action = decision['action'] as String?;
          if (action == 'skip') {
            await _completeSend(
              transferId: transferId,
              file: file,
              targetLabel: device.name,
              status: 'skipped',
              detail:
                  decision['detail'] as String? ?? AppCopy.text('uif9663874'),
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
            connection: prepared,
            filePath: file.path!,
            fileSize: file.size,
            offset: offset,
            transferId: transferId,
            fileName: file.name,
            startedAt: startedAt,
          );
          final result = await reader.readFrame(
              timeout: LanDirectTransportService.resultTimeoutFor(file.size));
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
      await prepared
          .guard(_writeFrame(socket, const {'type': 'batch_complete'}));
      return started;
    } catch (error) {
      Zap.log('LanDirectTransport: sendFilesToDevice failed: $error');
      // silentFailure only hides failures that happen before anything started,
      // so another transport can take over. A started batch is terminal and
      // must not leave its cards stuck in a sending state.
      if (started) {
        // Only mark transfers that belong to THIS batch as failed.
        for (final item in activeTransfers
            .where((t) => batchTransferIds.contains(t.id))
            .toList()) {
          if (!item.phase.isTerminal) {
            _putTransfer(item.copyWith(
              status: 'Failed',
              phase: TransferUiPhase.failed,
              detail: AppCopy.text('ui32ab404a', [(error).toString()]),
            ));
          }
        }
      }
      _cancelledTransferIds.removeAll(batchTransferIds);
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
    required PreparedLanConnection connection,
    required String filePath,
    required int fileSize,
    required int offset,
    required String transferId,
    required String fileName,
    required DateTime startedAt,
  }) async {
    final socket = connection.socket;
    final file = File(filePath);
    final reader = await file.open();
    var chunkSize = LanDirectTransportService._defaultChunkSize;
    var sent = offset;
    // Throttle: track when we last updated progress to avoid per-chunk async stalls.
    var lastProgressMs = DateTime.now().millisecondsSinceEpoch;
    var unflushed = 0;

    try {
      await reader.setPosition(offset);
      while (sent < fileSize) {
        final remaining = fileSize - sent;
        final readSize = remaining < chunkSize ? remaining : chunkSize;
        final chunk = await reader.read(readSize);
        if (chunk.isEmpty) {
          throw StateError('File ended before all bytes were sent.');
        }

        // socket.add only queues in Dart memory; disk reads outrun Wi-Fi, so
        // without a periodic flush the whole file piles up in RAM and progress
        // races ahead of the wire. Flushing every few MB bounds that backlog.
        socket.add(chunk);
        sent += chunk.length;
        unflushed += chunk.length;
        if (unflushed >= LanDirectTransportService._maxUnflushedBytes) {
          await connection.guard(socket.flush());
          unflushed = 0;
        }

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

      await connection.guard(socket.flush());
    } finally {
      await reader.close();
    }
  }
}
