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

    final prepared = preparedConnection ??
        await prepareDeviceConnection(
          device,
          endpoint: endpoint,
          connectTimeout: connectTimeout,
        );
    if (prepared == null) return false;

    // v2 receivers take the digest after the bytes, so nothing is hashed up
    // front. For v1, checksumFutures[i] pre-hashes validFiles[i]; file i+1 is
    // hashed while file i is sent.
    final trailerHash = prepared.version >= 2;
    final checksumFutures = List<Future<String?>>.filled(
      validFiles.length,
      Future.value(null),
      growable: false,
    );
    if (!trailerHash && validFiles.isNotEmpty) {
      checksumFutures[0] = startChecksum(0);
    }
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
        if (!trailerHash && index + 1 < validFiles.length) {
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
            if (trailerHash) 'hash': 'trailer' else 'sha256': checksum,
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
            trailerHash: trailerHash,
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
}
