part of 'offline_nearby_service.dart';

extension OfflineNearbyReceive on OfflineNearbyService {
  Future<_OfflineNearbyAcceptedRequest?> _promptIncomingRequest(
    String requestId,
    String senderLabel,
    List<_OfflineNearbyRequestFile> files, {
    String? senderUid,
    required _OfflineNearbySecureSession secureSession,
  }) async {
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    final storageHealth = Zap.find<StorageHealthService>();
    final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: totalSize,
    );
    final admission = _evaluateNearbyAdmission(senderUid);
    if (_nearbyFilesSafeToAutoAccept(
            secureSession, files, totalSize, receivePrefs.pendingPlan) &&
        _autoAcceptsNearby(admission, secureSession, initialHealth)) {
      final liveFiles = _liveNearbyFiles(files, secureSession);
      if (liveFiles.isEmpty) return null;
      return _acceptNearbyFiles(
        receivePrefs,
        requestId: requestId,
        senderLabel: senderLabel,
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
        secureSession: secureSession,
        liveFiles: liveFiles,
        cancelKind: TransferActionKind.cancel,
      );
    }

    if (admission.shouldReject) {
      // e.g. unauthorized_sender: not same account and not in friends list.
      throw _OfflineNearbyRequestRefused(admission.reason);
    }

    final decision = await _askNearbyAcceptance(
      receivePrefs,
      files,
      senderLabel,
      secureSession,
      initialDirectory,
      initialHealth,
    );
    if (decision == null) return null;

    final liveAcceptedFiles = _liveNearbyFiles(
      files.where((file) => decision.acceptedFileIds.contains(file.transferId)),
      secureSession,
    );
    if (liveAcceptedFiles.isEmpty) return null;

    if (!await _nearbyDecisionHasRoom(
        storageHealth, decision, liveAcceptedFiles)) {
      return _promptIncomingRequest(
        requestId,
        senderLabel,
        files,
        senderUid: senderUid,
        secureSession: secureSession,
      );
    }

    final acceptedRequest = _acceptNearbyFiles(
      receivePrefs,
      requestId: requestId,
      senderLabel: senderLabel,
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
      secureSession: secureSession,
      liveFiles: liveAcceptedFiles,
    );
    if (acceptedRequest.files.isEmpty) return null;
    return acceptedRequest;
  }

  /// A friend-preaccepted offer was already approved in the request dialog, as
  /// long as it is still the same files; anything else skips the prompt only
  /// when the files look safe.
  bool _nearbyFilesSafeToAutoAccept(
    _OfflineNearbySecureSession session,
    List<_OfflineNearbyRequestFile> files,
    int totalSize,
    PendingReceivePlan? approvedPlan,
  ) {
    if (session.friendPreaccepted) {
      final approved = [
        for (final file in files) approvedPlan?.fileForTransfer(file.transferId)
      ];
      bool unchanged(int i) =>
          approved[i]?.fileName == files[i].fileName &&
          approved[i]?.size == files[i].fileSize;
      final indexes = Iterable<int>.generate(files.length);
      if (indexes.every(unchanged)) return true;
      // Approved under another name or size: ask about what is really coming.
      if (approved.any((file) => file != null)) return false;
    }
    return AutoAcceptGuard.canAutoAccept(
      fileNames: files.map((file) => file.fileName),
      totalBytes: totalSize,
    );
  }

  void _stageNearbyContentKinds(List<_OfflineNearbyRequestFile> files) {
    for (final file in files) {
      if (file.fileSize <= 65536) {
        Zap.maybeFind<TransferHistoryMetadataService>()
            ?.stageContentKind(file.transferId, file.contentKind);
      }
    }
  }

  TransferAdmissionDecision _evaluateNearbyAdmission(String? senderUid) {
    return TransferAdmissionService.resolve().evaluateIncoming(
      senderUid: senderUid,
      recipientUid: _auth.currentUser?.uid,
      currentDeviceId: Zap.isRegistered<DeviceService>()
          ? Zap.find<DeviceService>().currentDeviceId
          : null,
      allowFriendClaim: true,
    );
  }

  /// The uid came inside the sender's own payload, so it is only a claim
  /// unless the session was keyed with the friend LAN secret. A bare claim
  /// of being this account or a friend gets the prompt, never auto-accept.
  bool _autoAcceptsNearby(
    TransferAdmissionDecision admission,
    _OfflineNearbySecureSession secureSession,
    StorageHealthResult initialHealth,
  ) {
    return secureSession.friendAuthenticated &&
        (admission.shouldAutoAccept ||
            (secureSession.friendPreaccepted &&
                admission.shouldNotifyForClaim)) &&
        initialHealth.writable &&
        initialHealth.enoughSpace;
  }

  List<_OfflineNearbyRequestFile> _liveNearbyFiles(
    Iterable<_OfflineNearbyRequestFile> files,
    _OfflineNearbySecureSession secureSession,
  ) {
    return files
        .where((file) => !secureSession.isTransferCancelled(file.transferId))
        .toList(growable: false);
  }

  Future<bool> _nearbyDecisionHasRoom(
    StorageHealthService storageHealth,
    TransferAcceptDecision decision,
    List<_OfflineNearbyRequestFile> liveAcceptedFiles,
  ) async {
    final storageResult = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded:
          liveAcceptedFiles.fold<int>(0, (sum, file) => sum + file.fileSize),
    );
    if (storageResult.writable && storageResult.enoughSpace) return true;
    AppToast.error(
      AppCopy.text('ui708f6d67'),
      detail: storageResult.errorMessage ?? AppCopy.text('ui9a8f1dc1'),
    );
    return false;
  }

  Future<TransferAcceptDecision?> _askNearbyAcceptance(
    ReceivePreferencesService receivePrefs,
    List<_OfflineNearbyRequestFile> files,
    String senderLabel,
    _OfflineNearbySecureSession secureSession,
    String initialDirectory,
    StorageHealthResult initialHealth,
  ) async {
    final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
    final offer = _watchOfflineNearbyOffer(secureSession, files);
    final decision = await TransferAcceptDialog.show(
      titleText: files.length > 1
          ? AppCopy.text('ui1aeb17a2')
          : AppCopy.text('uiaf565765'),
      senderLabel: senderLabel,
      summaryName:
          files.length > 1 ? '${files.length} files' : files.first.fileName,
      sizeLabel: FileSizeFormatter.format(totalSize),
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
    return decision;
  }

  /// Records the accepted files as the pending receive plan and lists each as
  /// waiting for the sender, with a cancel action.
  _OfflineNearbyAcceptedRequest _acceptNearbyFiles(
    ReceivePreferencesService receivePrefs, {
    required String requestId,
    required String senderLabel,
    required String destinationDirectory,
    required DuplicateNamePolicy duplicatePolicy,
    required _OfflineNearbySecureSession secureSession,
    required List<_OfflineNearbyRequestFile> liveFiles,
    TransferActionKind? cancelKind,
  }) {
    final acceptedRequest = _OfflineNearbyAcceptedRequest(
      requestId: requestId,
      senderLabel: senderLabel,
      destinationDirectory: destinationDirectory,
      duplicatePolicy: duplicatePolicy,
      secureSession: secureSession,
      files: {for (final file in liveFiles) file.transferId: file},
    );

    // Only now, so an offer nobody accepted leaves nothing in storage.
    _stageNearbyContentKinds(liveFiles);
    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: destinationDirectory,
        duplicatePolicy: duplicatePolicy,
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
        primaryKind: cancelKind,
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
