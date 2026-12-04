part of 'offline_nearby_service.dart';

extension OfflineNearbyReceive on OfflineNearbyService {
  Future<_OfflineNearbyAcceptedRequest?> _promptIncomingRequest(
    String requestId,
    String senderLabel,
    List<_OfflineNearbyRequestFile> files, {
    String? senderUid,
    required _OfflineNearbySecureSession secureSession,
  }) async {
    for (final file in files) {
      if (file.fileSize <= 65536) {
        Zap.maybeFind<TransferHistoryMetadataService>()
            ?.stageContentKind(file.transferId, file.contentKind);
      }
    }
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    final storageHealth = Zap.find<StorageHealthService>();
    final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: totalSize,
    );
    final myUid = _auth.currentUser?.uid;
    final admission = TransferAdmissionService.resolve().evaluateIncoming(
      senderUid: senderUid,
      recipientUid: myUid,
      currentDeviceId: Zap.isRegistered<DeviceService>()
          ? Zap.find<DeviceService>().currentDeviceId
          : null,
      allowFriendClaim: true,
    );

    // The uid came inside the sender's own payload, so it is only a claim
    // unless the session was keyed with the friend LAN secret. A bare claim
    // of being this account or a friend gets the prompt, never auto-accept.
    if (secureSession.friendAuthenticated &&
        (admission.shouldAutoAccept ||
            (secureSession.friendPreaccepted &&
                admission.shouldNotifyForClaim)) &&
        initialHealth.writable &&
        initialHealth.enoughSpace) {
      final liveFiles = files
          .where((file) => !secureSession.isTransferCancelled(file.transferId))
          .toList(growable: false);
      if (liveFiles.isEmpty) return null;
      final acceptedRequest = _OfflineNearbyAcceptedRequest(
        requestId: requestId,
        senderLabel: senderLabel,
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
        secureSession: secureSession,
        files: {for (final file in liveFiles) file.transferId: file},
      );

      receivePrefs.setPendingPlan(
        PendingReceivePlan(
          destinationDirectory: initialDirectory,
          duplicatePolicy: receivePrefs.duplicatePolicy,
          files: liveFiles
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

      for (var i = 0; i < liveFiles.length; i += 1) {
        final file = liveFiles[i];
        _addTransfer(
          ActiveTransfer(
            routeLabel: 'Nearby',
            id: file.transferId,
            fileName: file.fileName,
            status: 'Waiting for sender…',
            progress: 0.0,
            isDownload: true,
            targetLabel: senderLabel,
            batchIndex: i + 1,
            batchCount: liveFiles.length,
            phase: TransferUiPhase.waiting,
          ),
        );
        _setTransferActions(
          file.transferId,
          primaryLabel: AppCopy.text('ui35afca3b'),
          primaryKind: TransferActionKind.cancel,
          primaryAction: () {
            unawaited(_cancelNearbyIncomingTransfer(
              requestId: requestId,
              accepted: acceptedRequest,
              file: file,
            ));
          },
        );
      }
      return acceptedRequest;
    }

    if (admission.shouldReject) {
      // e.g. unauthorized_sender: not same account and not in friends list.
      throw _OfflineNearbyRequestRefused(admission.reason);
    }

    final offer = _watchOfflineNearbyOffer(secureSession, files);
    final decision = await TransferAcceptDialog.show(
      titleText: files.length > 1
          ? AppCopy.text('ui1aeb17a2')
          : AppCopy.text('uiaf565765'),
      senderLabel: senderLabel,
      summaryName:
          files.length > 1 ? '${files.length} files' : files.first.fileName,
      sizeLabel: '${(totalSize / (1024 * 1024)).toStringAsFixed(2)} MB',
      fileOptions: files
          .map(
            (file) => TransferAcceptFileOption(
              id: file.transferId,
              name: file.fileName,
              size: file.fileSize,
              relativePath: file.relativePath,
              sha256: file.sha256,
            ),
          )
          .toList(growable: false),
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: receivePrefs.duplicatePolicy,
      availableBytes: initialHealth.availableBytes,
      dismissWhen: offer.gone,
    );
    offer.dispose();
    if (decision == null) return null;

    final acceptedFiles = files
        .where((file) => decision.acceptedFileIds.contains(file.transferId))
        .toList(growable: false);
    final liveAcceptedFiles = acceptedFiles
        .where((file) => !secureSession.isTransferCancelled(file.transferId))
        .toList(growable: false);
    if (liveAcceptedFiles.isEmpty) return null;

    final storageResult = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded:
          liveAcceptedFiles.fold<int>(0, (sum, file) => sum + file.fileSize),
    );
    if (!storageResult.writable || !storageResult.enoughSpace) {
      AppToast.error(
        AppCopy.text('ui708f6d67'),
        detail: storageResult.errorMessage ?? AppCopy.text('ui9a8f1dc1'),
      );
      return _promptIncomingRequest(
        requestId,
        senderLabel,
        files,
        senderUid: senderUid,
        secureSession: secureSession,
      );
    }

    final acceptedRequest = _OfflineNearbyAcceptedRequest(
      requestId: requestId,
      senderLabel: senderLabel,
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
      secureSession: secureSession,
      files: {for (final file in liveAcceptedFiles) file.transferId: file},
    );

    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: decision.destinationDirectory,
        duplicatePolicy: decision.duplicatePolicy,
        files: liveAcceptedFiles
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

    for (var i = 0; i < liveAcceptedFiles.length; i += 1) {
      final file = liveAcceptedFiles[i];
      _addTransfer(
        ActiveTransfer(
          routeLabel: 'Nearby',
          id: file.transferId,
          fileName: file.fileName,
          status: 'Waiting for sender…',
          progress: 0.0,
          isDownload: true,
          targetLabel: senderLabel,
          batchIndex: i + 1,
          batchCount: liveAcceptedFiles.length,
          phase: TransferUiPhase.waiting,
        ),
      );
      _setTransferActions(
        file.transferId,
        primaryLabel: AppCopy.text('ui35afca3b'),
        primaryAction: () {
          unawaited(_cancelNearbyIncomingTransfer(
            requestId: requestId,
            accepted: acceptedRequest,
            file: file,
          ));
        },
      );
    }

    if (acceptedRequest.files.isEmpty) return null;
    return acceptedRequest;
  }
}

/// Closes the accept dialog once the sender has cancelled every offered file.
TransferOfferWatch _watchOfflineNearbyOffer(
  _OfflineNearbySecureSession session,
  List<_OfflineNearbyRequestFile> files,
) {
  final offer = TransferOfferWatch();
  session.onTransferCancelled = () {
    if (files.every((file) => session.isTransferCancelled(file.transferId))) {
      offer.markGone();
    }
  };
  offer.onDispose(() => session.onTransferCancelled = null);
  return offer;
}
