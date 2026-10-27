part of 'lan_direct_transport_service.dart';

extension LanDirectTransportServiceReceiveIo on LanDirectTransportService {
  Future<RandomAccessFile> _openPreallocatedReceiveFile({
    required File tempFile,
    required int size,
    required int offset,
  }) async {
    try {
      if (!await tempFile.parent.exists()) {
        await tempFile.parent.create(recursive: true);
      }
    } catch (_) {}
    if (offset > 0) {
      return tempFile.open(mode: FileMode.append);
    }
    final output = await tempFile.open(mode: FileMode.write);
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
    var tempDirPath = p.join(destinationDirectory, '.zap-temp');
    try {
      final dir = Directory(tempDirPath);
      if (!await dir.exists()) {
        await dir.create(recursive: true);
      }
    } catch (_) {
      tempDirPath = p.join(destinationDirectory, 'zap_temp');
      try {
        final dir = Directory(tempDirPath);
        if (!await dir.exists()) {
          await dir.create(recursive: true);
        }
      } catch (_) {
        tempDirPath = p.join(Directory.systemTemp.path, 'zap_temp');
        await Directory(tempDirPath)
            .create(recursive: true)
            .catchError((_) => Directory(tempDirPath));
      }
    }
    final tempPath = p.join(
      tempDirPath,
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
    String? actualSha256,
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
      final actual = actualSha256 ??
          await TransferChecksum.sha256ForFilePath(finalFile.path);
      if (actual?.toLowerCase() != expectedSha256.toLowerCase()) {
        if (await finalFile.exists()) await finalFile.delete();
        throw StateError('Checksum verification failed after saving.');
      }
    }
    return finalFile.path;
  }

  Future<void> _completeReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String savedPath,
    required String status,
  }) async {
    _lastNotificationMs.remove(transferId);
    _putTransfer(_find(transferId)!.copyWith(
      status: status == 'completed' ? 'Completed' : 'Skipped',
      progress: 1,
      phase: TransferUiPhase.completed,
      detail: status == "completed"
          ? AppCopy.text('ui44cad7a6')
          : AppCopy.text('uif9663874'),
    ));
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: 'My Device',
      isSender: false,
      status: status,
      filePath: savedPath,
    );
    if (status == 'completed') {
      await TransportTransferSupport.notifyCompleted(
        transferId: transferId,
        fileName: fileName,
        isDownload: true,
        detail: savedPath,
      );
    } else {
      await TransportTransferSupport.notifySkipped(
        transferId: transferId,
        fileName: fileName,
        isDownload: true,
        detail: savedPath,
      );
    }
    if (status == 'completed' &&
        Zap.find<ReceivePreferencesService>().autoOpenOnReceive) {
      await HistoryFileActionsService().openPath(savedPath);
    }
  }

  Future<void> _failReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String detail,
  }) async {
    _lastNotificationMs.remove(transferId);
    _putTransfer(_find(transferId)!.copyWith(
      status: 'Failed',
      phase: TransferUiPhase.failed,
      detail: detail,
    ));
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: 'My Device',
      isSender: false,
      status: 'failed',
    );
    await TransportTransferSupport.notifyFailed(
      transferId: transferId,
      fileName: fileName,
      isDownload: true,
      status: 'Could not save on this device',
      detail: detail,
    );
  }
}

class _LanDigestAccumulator {
  _LanDigestAccumulator() {
    _input = sha256.startChunkedConversion(_sink);
  }

  final _LanDigestSink _sink = _LanDigestSink();
  late final Sink<List<int>> _input;

  void add(List<int> bytes) => _input.add(bytes);

  String? close() {
    _input.close();
    return _sink.value?.toString();
  }
}

class _LanDigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest digest) => value = digest;

  @override
  void close() {}
}
