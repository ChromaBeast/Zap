part of 'offline_nearby_service.dart';

extension OfflineNearbyReceive on OfflineNearbyService {
  Future<_OfflineNearbyAcceptedRequest?> _promptIncomingRequest(
      String requestId,
      String senderLabel,
      List<_OfflineNearbyRequestFile> files,
      {String? senderUid,
      required _OfflineNearbySecureSession secureSession}) async {
    final receivePrefs = Get.find<ReceivePreferencesService>();
    final storageHealth = Get.find<StorageHealthService>();
    final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: totalSize,
    );
    final myUid = _auth.currentUser?.uid;
    if (senderUid != null &&
        myUid != null &&
        senderUid == myUid &&
        receivePrefs.autoAcceptSameAccount &&
        initialHealth.writable &&
        initialHealth.enoughSpace) {
      receivePrefs.setPendingPlan(
        PendingReceivePlan(
          destinationDirectory: initialDirectory,
          duplicatePolicy: receivePrefs.duplicatePolicy,
          files: files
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
    for (var i = 0; i < files.length; i += 1) {
      final file = files[i];
      _addTransfer(
        ActiveTransfer(
          id: file.transferId,
          fileName: file.fileName,
          status: 'Waiting for sender...',
          progress: 0.0,
          isDownload: true,
          targetLabel: senderLabel,
          batchIndex: i + 1,
          batchCount: files.length,
          phase: TransferUiPhase.waiting,
        ),
      );
    }
      return _OfflineNearbyAcceptedRequest(
        requestId: requestId,
        senderLabel: senderLabel,
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
        secureSession: secureSession,
        files: {for (final file in files) file.transferId: file},
      );
    }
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
    for (var i = 0; i < acceptedFiles.length; i += 1) {
      final file = acceptedFiles[i];
      _addTransfer(
        ActiveTransfer(
          id: file.transferId,
          fileName: file.fileName,
          status: 'Waiting for sender...',
          progress: 0.0,
          isDownload: true,
          targetLabel: senderLabel,
          batchIndex: i + 1,
          batchCount: acceptedFiles.length,
          phase: TransferUiPhase.waiting,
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

}
