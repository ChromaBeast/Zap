part of 'lan_direct_transport_service.dart';

/// A receive that is writing one temp file.
class _PartialWriter {
  _PartialWriter(this._reader);

  final _SocketReader _reader;
  final Completer<void> _done = Completer<void>();
  bool stopped = false;

  void stop() {
    stopped = true;
    _reader.close();
  }
}

/// Temp files a receive is still writing, by path.
final Map<String, _PartialWriter> _partialWriters = {};

extension LanDirectTransportServiceReceiveIo on LanDirectTransportService {
  /// Stops any earlier receive still writing [tempPath] and waits until it has
  /// closed the file. Bytes from a dropped attempt can still be in flight
  /// when the sender reconnects, and must not land after the resume offset
  /// has been read.
  Future<void> _settlePartialWriter(String tempPath) async {
    final writer = _partialWriters[tempPath];
    if (writer == null) return;
    writer.stop();
    await writer._done.future;
  }

  _PartialWriter _claimPartialWriter(String tempPath, _SocketReader reader) {
    final writer = _PartialWriter(reader);
    _partialWriters[tempPath] = writer;
    return writer;
  }

  void _releasePartialWriter(String tempPath, _PartialWriter writer) {
    if (identical(_partialWriters[tempPath], writer)) {
      _partialWriters.remove(tempPath);
    }
    writer._done.complete();
  }

  /// The temp directory is created by [_resolveIncomingPaths]; a failure to
  /// create or open here must surface so the receive is marked failed.
  Future<RandomAccessFile> _openReceiveFile(File tempFile,
      {bool append = false}) async {
    await tempFile.parent.create(recursive: true);
    return tempFile.open(mode: append ? FileMode.append : FileMode.write);
  }

  /// Removes a partial that will not be resumed: one keyed by a per-attempt
  /// transfer id (no resume key), a cancelled receive, or a file that failed
  /// verification. Keeping it would only leak storage in `.zap-temp`;
  /// resumable partials are kept by [_abandonIncoming] instead.
  Future<void> _discardPartial(File tempFile) async {
    try {
      if (await tempFile.exists()) await tempFile.delete();
    } on FileSystemException catch (error) {
      // Best effort: the transfer has already failed. Log only the OS error —
      // the exception's own message carries the user's file path.
      Zap.log('LanDirectTransport: partial cleanup failed (${error.osError})');
    }
  }

  /// Takes a slot now if one is free.
  bool _tryReserveIncomingSlot() {
    if (_activeIncomingSockets >=
        LanDirectTransportService.maxConcurrentIncoming) {
      return false;
    }
    _activeIncomingSockets += 1;
    return true;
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

  Future<_ResolvedIncoming> _resolveIncomingPaths({
    required String destinationDirectory,
    required String tempKey,
    required String fileName,
    required String? relativePath,
    required DuplicateNamePolicy duplicatePolicy,
  }) async {
    final safeRelative = TransportTransferSupport.buildSafeRelativePath(
      fileName: fileName,
      relativePath: relativePath,
    );
    final basePath = p.join(
      destinationDirectory,
      p.joinAll(p.posix.split(safeRelative)),
    );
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
      '${TransferStringUtils.sanitizeFilename(tempKey)}.part',
    );
    await _sweepStalePartials(tempDirPath);
    if (!await File(basePath).exists()) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath);
    }
    if (duplicatePolicy == DuplicateNamePolicy.skip) {
      return _ResolvedIncoming(
        finalPath: basePath,
        tempPath: tempPath,
        skip: true,
      );
    }
    if (duplicatePolicy == DuplicateNamePolicy.replace) {
      return _ResolvedIncoming(finalPath: basePath, tempPath: tempPath);
    }
    final candidate = await TransportTransferSupport.resolveAvailablePath(
      basePath,
    );
    return _ResolvedIncoming(finalPath: candidate, tempPath: tempPath);
  }

  /// Resumable partials survive failed attempts; ones nobody came back for
  /// within [LanDirectTransportService._partialMaxAge] are removed, once per
  /// app run.
  Future<void> _sweepStalePartials(String tempDirPath) async {
    if (_stalePartialsSwept) return;
    _stalePartialsSwept = true;
    final cutoff =
        DateTime.now().subtract(LanDirectTransportService._partialMaxAge);
    try {
      await for (final entity in Directory(tempDirPath).list()) {
        if (entity is! File || !entity.path.endsWith('.part')) continue;
        if ((await entity.stat()).modified.isBefore(cutoff)) {
          await entity.delete();
        }
      }
    } on FileSystemException catch (error) {
      Zap.log('LanDirectTransport: partial sweep failed (${error.osError})');
    }
  }

  Future<String> _finalizeIncoming({
    required _ResolvedIncoming resolved,
    required String? expectedSha256,
    String? actualSha256,
  }) async {
    return replaceWithVerifiedFile(
      tempPath: resolved.tempPath,
      finalPath: resolved.finalPath,
      expectedSha256: expectedSha256,
      actualSha256: actualSha256,
    );
  }

  Future<void> _completeReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String savedPath,
    required String status,
    required String senderLabel,
  }) async {
    _lastNotificationMs.remove(transferId);
    // A skipped file is decided before the receive row is created, so build it
    // here; force-unwrapping crashed the socket and dropped the rest of the batch.
    final transfer = _find(transferId) ??
        ActiveTransfer(
          routeLabel: 'LAN Direct',
          id: transferId,
          fileName: fileName,
          status: 'Skipped',
          progress: 1,
          isDownload: true,
          phase: TransferUiPhase.completed,
        );
    _putTransfer(
      transfer.copyWith(
        status: status == 'completed' ? 'Completed' : 'Skipped',
        progress: 1,
        phase: TransferUiPhase.completed,
        detail: status == "completed"
            ? AppCopy.text('ui44cad7a6')
            : AppCopy.text('uif9663874'),
      ),
    );
    _progressSamplers.remove(transferId);
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: senderLabel,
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
    if (status == 'completed') {
      await HistoryFileActionsService().handleReceived(
        savedPath,
        autoOpen: Zap.find<ReceivePreferencesService>().autoOpenOnReceive,
      );
    }
  }

  Future<void> _failReceive({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String detail,
    required String senderLabel,
  }) async {
    _lastNotificationMs.remove(transferId);
    _progressSamplers.remove(transferId);
    // A local cancel already set the card; the socket error is its echo.
    final cancelled = _cancelledTransferIds.remove(transferId);
    if (!cancelled) {
      _putTransfer(_find(transferId)!.copyWith(
        status: 'Failed',
        phase: TransferUiPhase.failed,
        detail: detail,
      ));
    }
    await _writeHistory(
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: senderLabel,
      isSender: false,
      status: cancelled ? 'cancelled' : 'failed',
    );
    if (cancelled) return;
    await TransportTransferSupport.notifyFailed(
      transferId: transferId,
      fileName: fileName,
      isDownload: true,
      status: 'Could not save on this device',
      detail: detail,
    );
  }
}
