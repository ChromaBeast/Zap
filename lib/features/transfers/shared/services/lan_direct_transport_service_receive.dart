part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceive on LanDirectTransportService {
  Future<void> _handleIncomingSocket(Socket socket) async {
    final reader = _SocketReader(socket);
    try {
      final hello = await reader.readFrame(
        timeout: LanDirectTransportService._frameTimeout,
      );
      final sameAccount =
          hello['senderUid'] == _authService.currentUser?.uid &&
              hello['targetDeviceId'] == _deviceService.currentDeviceId;
      final prefs = AppResources.find<ReceivePreferencesService>();
      if (!sameAccount) {
        await _writeFrame(socket, {
          'accepted': false,
          'reason': 'unauthorized_sender',
        });
        return;
      }
      if (!prefs.autoAcceptSameAccount) {
        await _writeFrame(socket, {
          'accepted': false,
          'reason': 'manual_accept_required',
        });
        return;
      }
      await _writeFrame(socket, {'accepted': true});

      while (true) {
        final frame = await reader.readFrame(timeout: const Duration(minutes: 10));
        if (frame['type'] == 'batch_complete') break;
        if (frame['type'] != 'file_offer') break;
        await _receiveFile(socket, reader, frame);
      }
    } catch (error) {
      AppResources.log('LanDirectTransport: incoming socket failed: $error');
    } finally {
      await socket.flush();
      await socket.close();
    }
  }

  Future<void> _receiveFile(
    Socket socket,
    _SocketReader reader,
    Map<String, dynamic> frame,
  ) async {
    final transferId = frame['transferId'] as String? ?? const Uuid().v4();
    final fileName = frame['fileName'] as String? ?? 'Incoming file';
    final relativePath = frame['relativePath'] as String?;
    final size = (frame['size'] as num?)?.toInt() ?? 0;
    final expectedSha256 = frame['sha256'] as String?;
    final prefs = AppResources.find<ReceivePreferencesService>();
    final destination = await prefs.initialDirectory();
    final storage = await AppResources.find<StorageHealthService>().checkIncomingCapacity(
      directoryPath: destination,
      bytesNeeded: size,
    );
    if (!storage.writable || !storage.enoughSpace) {
      await _writeFrame(socket, {
        'action': 'reject',
        'detail': storage.errorMessage ?? 'Not enough storage.',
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
      );
      return;
    }
    final tempFile = File(resolved.tempPath);
    await tempFile.parent.create(recursive: true);
    final existing = await tempFile.exists() ? await tempFile.length() : 0;
    final offset = existing > size ? 0 : existing;
    if (existing > size && await tempFile.exists()) await tempFile.delete();
    _putTransfer(ActiveTransfer(
      id: transferId,
      fileName: fileName,
      status: 'Receiving over local network...',
      progress: size == 0 ? 0 : offset / size,
      isDownload: true,
      phase: TransferUiPhase.transferring,
      detail: 'Route: LAN socket',
    ));
    await _notifyStart(transferId, fileName, true, 'Route: LAN socket');
    await _writeFrame(socket, {'action': 'receive', 'offset': offset});
    final startedAt = DateTime.now();
    final sink = tempFile.openWrite(
      mode: offset > 0 ? FileMode.append : FileMode.write,
    );
    try {
      var written = offset;
      while (written < size) {
        final chunk = await reader.readBytes(
          (size - written) < LanDirectTransportService._chunkSize
              ? (size - written)
              : LanDirectTransportService._chunkSize,
          timeout: const Duration(minutes: 3),
        );
        sink.add(chunk);
        written += chunk.length;
        await sink.flush();
        await _updateProgress(
          transferId: transferId,
          fileName: fileName,
          isDownload: true,
          bytesDone: written,
          bytesTotal: size,
          startedAt: startedAt,
        );
      }
    } finally {
      await sink.close();
    }
    try {
      final savedPath = await _finalizeIncoming(
        resolved: resolved,
        expectedSha256: expectedSha256,
      );
      await _completeReceive(
        transferId: transferId,
        fileName: fileName,
        fileSize: size,
        savedPath: savedPath,
        status: 'completed',
      );
      await _writeFrame(socket, {
        'status': 'completed',
        'detail': 'Saved on this device over LAN.',
      });
    } catch (error) {
      await _failReceive(
        transferId: transferId,
        fileName: fileName,
        fileSize: size,
        detail: error.toString(),
      );
      await _writeFrame(socket, {
        'status': 'failed',
        'detail': error.toString(),
      });
    }
  }

  Future<_ResolvedIncoming> _resolveIncomingPaths({
    required String destinationDirectory,
    required String transferId,
    required String fileName,
    required String? relativePath,
    required DuplicateNamePolicy duplicatePolicy,
  }) async {
    final safeRelative = TransportTransferSupport.buildSafeRelativePath(
      fileName: fileName,
      relativePath: relativePath,
    );
    final basePath =
        p.join(destinationDirectory, p.joinAll(p.posix.split(safeRelative)));
    final tempPath = p.join(
      destinationDirectory,
      '.zap-temp',
      '${TransferStringUtils.sanitizeFilename(transferId)}.part',
    );
    if (!await File(basePath).exists()) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath);
    }
    if (duplicatePolicy == DuplicateNamePolicy.skip) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath, skip: true);
    }
    if (duplicatePolicy == DuplicateNamePolicy.replace) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath);
    }
    final candidate = await TransportTransferSupport.resolveAvailablePath(
      basePath,
    );
    return _ResolvedIncoming(finalPath: candidate, tempPath: tempPath);
  }

  Future<String> _finalizeIncoming({
    required _ResolvedIncoming resolved,
    required String? expectedSha256,
  }) async {
    final tempFile = File(resolved.tempPath);
    final finalFile = File(resolved.finalPath);
    await finalFile.parent.create(recursive: true);
    if (await finalFile.exists()) await finalFile.delete();
    try {
      await tempFile.rename(finalFile.path);
    } on FileSystemException {
      await tempFile.copy(finalFile.path);
      if (await tempFile.exists()) await tempFile.delete();
    }
    if (expectedSha256 != null && expectedSha256.isNotEmpty) {
      final actual = await TransferChecksum.sha256ForFilePath(finalFile.path);
      if (actual != expectedSha256) {
        if (await finalFile.exists()) await finalFile.delete();
        throw StateError('Checksum verification failed after saving.');
      }
    }
    return finalFile.path;
  }
}
