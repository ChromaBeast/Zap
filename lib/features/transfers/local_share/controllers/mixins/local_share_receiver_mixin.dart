part of '../local_share_workflow.dart';

mixin _LocalShareReceiverMixin on _LocalShareStateMixin {
  Future<void> _showAcceptDialog(
      String fileName, String deviceId, int size, String transferId,
      {String? transferSessionId, String? relativePath}) async {
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    final automation = Zap.find<TransferAutomationService>();
    final storageHealth = Zap.find<StorageHealthService>();
    final initialDirectory = await receivePrefs.initialDirectory();
    final senderDevice = _deviceService.myDevices.firstWhereOrNull(
      (device) => device.id == deviceId,
    );
    final senderLabel = sanitizeSenderLabel(senderDevice?.name,
        senderId: deviceId, fallback: 'Device');
    _addTransfer(
      transferId,
      fileName,
      isDownload: true,
      targetLabel: senderLabel,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.waiting,
    );
    final autoPlan = automation.resolveAutoReceivePlan(
      sourceDeviceId: deviceId,
      fileName: fileName,
      defaultDirectory: initialDirectory,
      sameLocalNetwork: _deviceService.isLikelySameLocalNetwork(senderDevice),
    );
    final effectiveInitialDirectory =
        autoPlan?.destinationDirectory ?? initialDirectory;
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: effectiveInitialDirectory,
      bytesNeeded: size,
    );
    final incoming = _LocalIncomingFile(
      fileName,
      deviceId,
      senderLabel,
      size,
      transferId,
      transferSessionId,
      relativePath,
    );
    final roomForAutoAccept =
        initialHealth.writable && initialHealth.enoughSpace;
    final route = LocalShareAcceptPolicy.route(
      fileName: fileName,
      size: size,
      autoPlanAccepts: autoPlan?.autoAccept == true,
      autoAcceptSameAccount: receivePrefs.autoAcceptSameAccount,
      quickAccept: false,
      roomForAutoAccept: roomForAutoAccept,
      relativePath: relativePath,
    );
    if (route == LocalIncomingRoute.autoPlan) {
      if (_startAcceptedDownload(receivePrefs, effectiveInitialDirectory,
          receivePrefs.duplicatePolicy, incoming)) {
        AppToast.success(
          AppCopy.text('ui5d8d5261'),
          detail: AppCopy.text('uid2ed9494', [effectiveInitialDirectory]),
        );
      }
      return;
    }
    if (route == LocalIncomingRoute.autoSameAccount) {
      if (_startAcceptedDownload(receivePrefs, initialDirectory,
          receivePrefs.duplicatePolicy, incoming)) {
        AppToast.success(
          AppCopy.text('ui8abd0241', [senderLabel]),
          detail: AppCopy.text('ui38a50b10'),
        );
      }
      return;
    }
    await _confirmLocalIncoming(
      receivePrefs,
      storageHealth,
      effectiveInitialDirectory,
      initialHealth,
      incoming,
    );
  }

  /// Asks the receiver (or applies the quick-accept defaults) and then starts
  /// the download, rejecting or re-asking as needed.
  Future<void> _confirmLocalIncoming(
    ReceivePreferencesService receivePrefs,
    StorageHealthService storageHealth,
    String effectiveInitialDirectory,
    StorageHealthResult initialHealth,
    _LocalIncomingFile incoming,
  ) async {
    final fileName = incoming.fileName;
    final size = incoming.size;
    final transferId = incoming.transferId;
    final (:decision, :senderGone) = await _decideLocalIncoming(
      receivePrefs,
      effectiveInitialDirectory,
      initialHealth,
      incoming,
    );
    if (decision == null && senderGone) {
      // The sender's cancel already finalized this row; nothing to reject.
      _scheduleCleanup(transferId);
      return;
    }
    if (decision == null) {
      _rejectLocalIncoming(transferId, incoming.transferSessionId);
      return;
    }

    final storageResult = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded: size,
    );
    if (!storageResult.writable || !storageResult.enoughSpace) {
      AppToast.error(
        AppCopy.text('ui708f6d67'),
        detail: storageResult.errorMessage ?? AppCopy.text('ui9a8f1dc1'),
      );
      unawaited(_showAcceptDialog(fileName, incoming.deviceId, size, transferId,
          transferSessionId: incoming.transferSessionId,
          relativePath: incoming.relativePath));
      return;
    }

    if (!_startAcceptedDownload(receivePrefs, decision.destinationDirectory,
        decision.duplicatePolicy, incoming)) {
      return;
    }
    AppToast.loading(AppCopy.text('uiddec938b', [(fileName).toString()]));
  }

  void _rejectLocalIncoming(String transferId, String? transferSessionId) {
    _webRTCManager.rejectIncomingTransfer(
        transferSessionId: transferSessionId, transferId: transferId);
    _update(
      transferId,
      status: 'Rejected',
      phase: TransferUiPhase.cancelled,
    );
    _scheduleCleanup(transferId);
  }

  /// Records where the file is saved, tells the sender to start and shows the
  /// transfer as downloading. False when the sender has meanwhile withdrawn
  /// the file or replaced it with another one.
  bool _startAcceptedDownload(
    ReceivePreferencesService receivePrefs,
    String destinationDirectory,
    DuplicateNamePolicy duplicatePolicy,
    _LocalIncomingFile incoming,
  ) {
    if (!_webRTCManager.isIncomingOfferCurrent(
      transferSessionId: incoming.transferSessionId,
      transferId: incoming.transferId,
      fileName: incoming.fileName,
      size: incoming.size,
      relativePath: incoming.relativePath ?? '',
    )) {
      _dropReplacedOffer(incoming);
      return false;
    }
    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: destinationDirectory,
        duplicatePolicy: duplicatePolicy,
        files: [
          ReceiveFilePlan(
            fileName: incoming.fileName,
            size: incoming.size,
            transferId: incoming.transferId,
            relativePath: incoming.relativePath,
          ),
        ],
      ),
    );
    _webRTCManager.acceptIncomingTransfer(
      transferSessionId: incoming.transferSessionId,
      transferId: incoming.transferId,
      fileName: incoming.fileName,
      size: incoming.size,
      relativePath: incoming.relativePath ?? '',
    );
    _update(
      incoming.transferId,
      status: 'Downloading…',
      phase: TransferUiPhase.transferring,
    );
    _setLiveCancelAction(incoming.transferId);
    return true;
  }

  /// Ends the row of a file that is no longer on offer. When the new offer
  /// reuses the id, the row is already its own and stays.
  void _dropReplacedOffer(_LocalIncomingFile incoming) {
    if (_webRTCManager.isIncomingOfferCurrent(
      transferSessionId: incoming.transferSessionId,
      transferId: incoming.transferId,
    )) {
      return;
    }
    _update(
      incoming.transferId,
      status: 'Cancelled',
      phase: TransferUiPhase.cancelled,
    );
    _scheduleCleanup(incoming.transferId);
  }

  /// Quick-accept builds the decision from the defaults; otherwise the dialog
  /// asks. A null decision with `senderGone` means the sender cancelled first.
  Future<({TransferAcceptDecision? decision, bool senderGone})>
      _decideLocalIncoming(
    ReceivePreferencesService receivePrefs,
    String initialDirectory,
    StorageHealthResult initialHealth,
    _LocalIncomingFile incoming,
  ) async {
    final fileName = incoming.fileName;
    final size = incoming.size;
    final transferId = incoming.transferId;
    final quick = LocalShareAcceptPolicy.route(
          fileName: fileName,
          size: size,
          autoPlanAccepts: false,
          autoAcceptSameAccount: false,
          quickAccept: receivePrefs.quickAccept,
          roomForAutoAccept: false,
          relativePath: incoming.relativePath,
        ) ==
        LocalIncomingRoute.quick;
    if (quick) {
      return (
        decision: TransferAcceptDecision(
          acceptedFileIds: [transferId],
          destinationDirectory: initialDirectory,
          duplicatePolicy: receivePrefs.duplicatePolicy,
          rememberSenderTrust: false,
        ),
        senderGone: false,
      );
    }
    final sizeLabel = FileSizeFormatter.format(size);
    // The sender cancelling finalizes this transfer id before it starts.
    final offer = TransferOfferWatch()
      ..watchListener<WebRTCTransferFinalization>(
        add: _webRTCManager.addTransferFinalizedListener,
        remove: _webRTCManager.removeTransferFinalizedListener,
        isGoneEvent: (finalization) => finalization.transferId == transferId,
      );
    final decision = await TransferAcceptDialog.show(
      titleText: AppCopy.text('uiaf565765'),
      senderLabel: 'Device: ${incoming.senderLabel}',
      summaryName: fileName,
      sizeLabel: sizeLabel,
      fileOptions: [
        TransferAcceptFileOption(
          id: transferId,
          name: fileName,
          size: size,
          relativePath: incoming.relativePath,
        ),
      ],
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: receivePrefs.duplicatePolicy,
      availableBytes: initialHealth.availableBytes,
      dismissWhen: offer.gone,
    );
    final senderGone = offer.isGone;
    offer.dispose();
    return (decision: decision, senderGone: senderGone);
  }
}

/// The file offered by a device of the same account.
class _LocalIncomingFile {
  const _LocalIncomingFile(
    this.fileName,
    this.deviceId,
    this.senderLabel,
    this.size,
    this.transferId,
    this.transferSessionId,
    this.relativePath,
  );

  final String fileName;
  final String deviceId;
  final String senderLabel;
  final int size;
  final String transferId;
  final String? transferSessionId;

  /// Where the sender wants the file, which may name it differently.
  final String? relativePath;
}
