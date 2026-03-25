part of 'offline_nearby_service.dart';

extension OfflineNearbyReceive on OfflineNearbyService {
  Future<_OfflineNearbyAcceptedRequest?> _promptIncomingRequest(
      String requestId,
      String senderLabel,
      List<_OfflineNearbyRequestFile> files,
      {required _OfflineNearbySecureSession secureSession}) async {
    final receivePrefs = Get.find<ReceivePreferencesService>();
    final storageHealth = Get.find<StorageHealthService>();
    final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: totalSize,
    );
    final decision = await TransferAcceptDialog.show(
      titleText: files.length > 1 ? 'Incoming Files' : 'Incoming File',
      senderLabel: senderLabel,
      summaryName:
          files.length > 1 ? '${files.length} files' : files.first.fileName,
      sizeLabel: '${(totalSize / (1024 * 1024)).toStringAsFixed(2)} MB',
      fileOptions: files
          .map((file) => TransferAcceptFileOption(
                id: file.transferId,
                name: file.fileName,
                size: file.fileSize,
                relativePath: file.relativePath,
                sha256: file.sha256,
              ))
          .toList(growable: false),
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: receivePrefs.duplicatePolicy,
      availableBytes: initialHealth.availableBytes,
    );
    if (decision == null) return null;

    final acceptedFiles = files
        .where((file) => decision.acceptedFileIds.contains(file.transferId))
        .toList(growable: false);
    final selectedBytes =
        acceptedFiles.fold<int>(0, (sum, file) => sum + file.fileSize);
    final storageResult = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded: selectedBytes,
    );
    if (!storageResult.writable || !storageResult.enoughSpace) {
      AppToast.error(
        'Not enough storage',
        detail: storageResult.errorMessage ??
            'Choose another folder and try again.',
      );
      return _promptIncomingRequest(
        requestId,
        senderLabel,
        files,
        secureSession: secureSession,
      );
    }

    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: decision.destinationDirectory,
        duplicatePolicy: decision.duplicatePolicy,
        files: acceptedFiles
            .map(
              (file) => ReceiveFilePlan(
                fileName: file.fileName,
                size: file.fileSize,
                transferId: file.transferId,
                relativePath: file.relativePath,
                sha256: file.sha256,
              ),
            )
            .toList(growable: false),
      ),
    );
    for (final file in acceptedFiles) {
      _addTransfer(
        ActiveTransfer(
          id: file.transferId,
          fileName: file.fileName,
          status: 'Waiting for sender...',
          progress: 0.0,
          isDownload: true,
        ),
      );
    }
    return _OfflineNearbyAcceptedRequest(
      requestId: requestId,
      senderLabel: senderLabel,
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
      secureSession: secureSession,
      files: {for (final file in acceptedFiles) file.transferId: file},
    );
  }

  Future<void> _handleIncomingUpload(HttpRequest request) async {
    final requestId = request.uri.queryParameters['requestId'] ?? '';
    final transferId = request.uri.queryParameters['transferId'] ?? '';
    final accepted = _acceptedRequests[requestId];
    final file = accepted?.fileForTransfer(transferId);
    final session = await _verifiedSecureSession(request, requestId);
    if (accepted == null || file == null || session == null) {
      await _writeJson(
        request.response,
        HttpStatus.notFound,
        {'ok': false, 'error': 'transfer-not-accepted'},
      );
      return;
    }

    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    await tempFile.parent.create(recursive: true);
    final nextChunkIndex =
        await _nextChunkIndexForTemp(tempFile, file.fileSize);
    final chunkIndex =
        int.tryParse(request.headers.value('x-unishare-chunk-index') ?? '') ??
            -1;
    final plainSize =
        int.tryParse(request.headers.value('x-unishare-plain-size') ?? '') ??
            -1;
    final payload = await _readEncryptedUpload(request);
    if (chunkIndex != nextChunkIndex || plainSize < 0) {
      await _writeJson(
        request.response,
        HttpStatus.conflict,
        {'ok': false, 'error': 'unexpected-chunk'},
      );
      return;
    }
    final plainBytes = await _decryptChunk(
      session,
      transferId,
      chunkIndex,
      file.fileSize,
      plainSize,
      payload,
    );
    if (plainBytes.length != plainSize) {
      await _writeJson(
        request.response,
        HttpStatus.badRequest,
        {'ok': false, 'error': 'chunk-size-mismatch'},
      );
      return;
    }
    await tempFile.writeAsBytes(plainBytes, mode: FileMode.append, flush: true);
    final writtenBytes = await tempFile.length();
    _updateTransfer(
      transferId,
      status: chunkIndex > 0 ? 'Resuming...' : 'Receiving...',
      progress: file.fileSize <= 0 ? 0.0 : writtenBytes / file.fileSize,
    );

    try {
      if (writtenBytes < file.fileSize) {
        await _writeJson(
          request.response,
          HttpStatus.ok,
          {'ok': true, 'complete': false, 'receivedBytes': writtenBytes},
        );
        return;
      }

      final savedPath = await _completeIncomingUpload(
        requestId,
        transferId,
        accepted,
        file,
        resolution,
      );
      await _writeJson(
        request.response,
        HttpStatus.ok,
        {'ok': true, 'complete': true, 'savedPath': savedPath},
      );
    } catch (e) {
      await _failIncomingUpload(transferId, accepted, file, e);
      await _writeJson(
        request.response,
        HttpStatus.internalServerError,
        {'ok': false, 'error': e.toString()},
      );
    }
  }
}
