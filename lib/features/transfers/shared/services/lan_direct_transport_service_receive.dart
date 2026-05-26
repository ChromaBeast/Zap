part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceive on LanDirectTransportService {
  Future<void> _handleIncomingSocket(Socket socket) async {
    final reader = _SocketReader(socket);
    try {
      final hello = await reader.readFrame(
        timeout: LanDirectTransportService._frameTimeout,
      );
      final admission = TransferAdmissionService.resolve().evaluateIncoming(
        senderUid: hello['senderUid'] as String?,
        recipientUid: _authService.currentUser?.uid,
        targetDeviceId: hello['targetDeviceId'] as String?,
        currentDeviceId: _deviceService.currentDeviceId,
      );
      if (!admission.shouldAutoAccept) {
        await _writeFrame(socket, {
          'accepted': false,
          'reason': admission.reason,
        });
        return;
      }
      final queuePosition = _incomingQueuePosition();
      await _writeFrame(socket, {
        'accepted': true,
        if (queuePosition > 0) 'queuePosition': queuePosition,
      });

      await _acquireIncomingSlot();
      try {
        while (true) {
          final frame =
              await reader.readFrame(timeout: const Duration(minutes: 10));
          if (frame['type'] == 'batch_complete') break;
          if (frame['type'] != 'file_offer') break;
          await _receiveFile(socket, reader, frame);
        }
      } finally {
        _releaseIncomingSlot();
      }
    } catch (error) {
      Zap.log('LanDirectTransport: incoming socket failed: $error');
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
    final prefs = Zap.find<ReceivePreferencesService>();
    final destination = await prefs.initialDirectory();
    final storage =
        await Zap.find<StorageHealthService>().checkIncomingCapacity(
      directoryPath: destination,
      bytesNeeded: size,
    );
    if (!storage.writable || !storage.enoughSpace) {
      await _writeFrame(socket, {
        'action': 'reject',
        'reason': 'REJECT_NO_SPACE',
        'detail': storage.errorMessage ?? 'Not enough storage.',
        if (storage.availableBytes != null)
          'availableBytes': storage.availableBytes,
        if (storage.requiredBytesWithHeadroom != null)
          'requiredBytesWithHeadroom': storage.requiredBytesWithHeadroom,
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
    final progressFile = File('${resolved.tempPath}.progress');
    await tempFile.parent.create(recursive: true);
    final storedProgress = await _readReceiveProgress(progressFile);
    final existing = storedProgress ??
        (await tempFile.exists() ? await tempFile.length() : 0);
    final offset = existing > size ? 0 : existing;
    if (existing > size && await tempFile.exists()) {
      await tempFile.delete();
      if (await progressFile.exists()) await progressFile.delete();
    }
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
    final output = await _openPreallocatedReceiveFile(
      tempFile: tempFile,
      size: size,
      offset: offset,
    );
    var written = offset;
    var receiveCompleted = false;
    try {
      while (written < size) {
        final chunk = await reader.readBytes(
          (size - written) < LanDirectTransportService._defaultChunkSize
              ? (size - written)
              : LanDirectTransportService._defaultChunkSize,
          timeout: LanDirectTransportService._frameTimeout,
        );
        await output.writeFrom(chunk);
        written += chunk.length;
        await _writeReceiveProgress(progressFile, written);
        await _updateProgress(
          transferId: transferId,
          fileName: fileName,
          isDownload: true,
          bytesDone: written,
          bytesTotal: size,
          startedAt: startedAt,
        );
      }
      receiveCompleted = true;
    } finally {
      if (!receiveCompleted && written < size) {
        try {
          await output.truncate(written);
        } catch (_) {}
      }
      await output.close();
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
      if (await progressFile.exists()) await progressFile.delete();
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

  Future<RandomAccessFile> _openPreallocatedReceiveFile({
    required File tempFile,
    required int size,
    required int offset,
  }) async {
    if (offset > 0) {
      return tempFile.open(mode: FileMode.append);
    }
    final output = await tempFile.open(mode: FileMode.write);
    await output.truncate(size);
    await output.setPosition(offset);
    return output;
  }

  Future<int?> _readReceiveProgress(File progressFile) async {
    try {
      if (!await progressFile.exists()) return null;
      return int.tryParse((await progressFile.readAsString()).trim());
    } catch (_) {
      return null;
    }
  }

  int _incomingQueuePosition() {
    if (_activeIncomingSockets <
        LanDirectTransportService.maxConcurrentIncoming) {
      return 0;
    }
    return _incomingQueue.length + 1;
  }

  Future<void> _acquireIncomingSlot() async {
    if (_activeIncomingSockets <
        LanDirectTransportService.maxConcurrentIncoming) {
      _activeIncomingSockets += 1;
      return;
    }
    final waiter = Completer<void>();
    _incomingQueue.addLast(waiter);
    await waiter.future;
  }

  void _releaseIncomingSlot() {
    if (_incomingQueue.isNotEmpty) {
      final next = _incomingQueue.removeFirst();
      if (!next.isCompleted) {
        next.complete();
      }
      return;
    }
    if (_activeIncomingSockets > 0) {
      _activeIncomingSockets -= 1;
    }
  }

  Future<void> _writeReceiveProgress(File progressFile, int written) async {
    try {
      await progressFile.writeAsString(written.toString(), flush: false);
    } catch (_) {}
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
      return _ResolvedIncoming(
          finalPath: basePath, tempPath: tempPath, skip: true);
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
