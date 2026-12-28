part of '../remote_share_workflow.dart';

Future<void> _handleRemoteShareAcceptDialog(
  _RemoteShareStateMixin controller, {
  required String fileName,
  required String senderId,
  required int size,
  required String transferId,
  String? remoteUserId,
  String? relativePath,
  String? sha256,
  String? transferSessionId,
}) async {
  final receivePrefs = Zap.find<ReceivePreferencesService>();
  final storageHealth = Zap.find<StorageHealthService>();
  final initialDirectory = await receivePrefs.initialDirectory();
  final initialHealth = await storageHealth.checkIncomingCapacity(
    directoryPath: initialDirectory,
    bytesNeeded: size,
  );
  final offer = _RemoteIncomingOffer(
    controller,
    fileName: fileName,
    senderId: senderId,
    size: size,
    transferId: transferId,
    remoteUserId: remoteUserId,
    relativePath: relativePath,
    sha256: sha256,
    transferSessionId: transferSessionId,
    senderLabel: _remoteSenderLabel(
      controller,
      senderId,
      remoteUserId: remoteUserId,
    ),
  );
  final admission = TransferAdmissionService.resolve().evaluateIncoming(
    senderUid: remoteUserId,
    recipientUid: controller._authService.currentUser?.uid,
    currentDeviceId: controller._deviceService.currentDeviceId,
    allowTrustedFriendAutoAccept: true,
  );
  if (admission.shouldAutoAccept &&
      AutoAcceptGuard.canAutoAccept(fileNames: [fileName], totalBytes: size) &&
      initialHealth.writable &&
      initialHealth.enoughSpace &&
      offer.withinAutoAcceptAllowance(receivePrefs)) {
    offer.acceptUnasked(receivePrefs, initialDirectory);
    return;
  }
  if (remoteUserId != null &&
      (admission.shouldReject || admission.shouldNotifyForClaim)) {
    offer.reject();
    Zap.log(
      'RemoteShare: rejected incoming transfer by admission policy '
      '(${admission.reason})',
    );
    return;
  }
  final (:decision, :declined, :senderGone) =
      await offer.ask(receivePrefs, initialDirectory, initialHealth);
  if (decision == null) {
    offer.handleNoDecision(declined: declined, senderGone: senderGone);
    return;
  }

  if (!await _remoteDecisionHasRoom(storageHealth, decision, size)) {
    unawaited(offer.promptAgain());
    return;
  }

  if (!offer.accept(receivePrefs, decision.destinationDirectory,
      decision.duplicatePolicy)) {
    offer.showGone();
    return;
  }
  AppToast.loading(AppCopy.text('uiddec938b', [(fileName).toString()]));
  final effectiveId = offer.trackDownload();
  _notifyRemoteReceiving(effectiveId, fileName);
}

Future<bool> _remoteDecisionHasRoom(
  StorageHealthService storageHealth,
  TransferAcceptDecision decision,
  int size,
) async {
  final storageResult = await storageHealth.checkIncomingCapacity(
    directoryPath: decision.destinationDirectory,
    bytesNeeded: size,
  );
  if (storageResult.writable && storageResult.enoughSpace) return true;
  AppToast.error(
    AppCopy.text('ui708f6d67'),
    detail: storageResult.errorMessage ?? AppCopy.text('ui9a8f1dc1'),
  );
  return false;
}

void _notifyRemoteReceiving(String transferId, String fileName) {
  if (!Zap.isRegistered<NotificationService>()) return;
  Zap.find<NotificationService>().showTransferStartedNotification(
    transferId: transferId,
    fileName: fileName,
    isDownload: true,
    status: 'Receiving on this device…',
    detail: AppCopy.text('ui9396bdf6'),
    stage: TransferNotificationStage.transferring,
  );
}

/// One incoming remote file offer and the steps for accepting, rejecting or
/// tracking it.
class _RemoteIncomingOffer {
  _RemoteIncomingOffer(
    this.controller, {
    required this.fileName,
    required this.senderId,
    required this.size,
    required this.transferId,
    required this.remoteUserId,
    required this.relativePath,
    required this.sha256,
    required this.transferSessionId,
    required this.senderLabel,
  });

  final _RemoteShareStateMixin controller;
  final String fileName;
  final String senderId;
  final int size;
  final String transferId;
  final String? remoteUserId;
  final String? relativePath;
  final String? sha256;
  final String? transferSessionId;
  final String senderLabel;

  /// What [withinAutoAcceptAllowance] counted, to give back if need be.
  Object? _allowance;

  /// Files arrive one offer at a time here, so a running total per sender
  /// stands in for the batch limits. The user's own devices have none.
  bool withinAutoAcceptAllowance(ReceivePreferencesService receivePrefs) {
    final senderUid = _countedSender;
    if (senderUid == null) return true;
    _allowance = receivePrefs.autoAcceptLedger
        .tryReserve(senderUid, fileCount: 1, totalBytes: size);
    return _allowance != null;
  }

  /// Accepts what [withinAutoAcceptAllowance] let through, or gives the
  /// allowance back when the file is no longer on offer.
  void acceptUnasked(ReceivePreferencesService receivePrefs, String directory) {
    if (accept(receivePrefs, directory, receivePrefs.duplicatePolicy)) {
      _announceTrustedAutoAccept(fileName, senderLabel);
      trackDownload();
      return;
    }
    final allowance = _allowance;
    if (allowance != null) receivePrefs.autoAcceptLedger.release(allowance);
  }

  String? get _countedSender =>
      remoteUserId == controller._authService.currentUser?.uid
          ? null
          : remoteUserId;

  void setPlan(
    ReceivePreferencesService receivePrefs,
    String destinationDirectory,
    DuplicateNamePolicy duplicatePolicy,
  ) {
    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: destinationDirectory,
        duplicatePolicy: duplicatePolicy,
        files: [
          ReceiveFilePlan(
            fileName: fileName,
            size: size,
            transferId: transferId,
            relativePath: relativePath,
            sha256: sha256,
          ),
        ],
      ),
    );
  }

  /// Records where the file is saved, then tells the sender to start. False
  /// when the sender has meanwhile withdrawn the file or replaced it with
  /// another one, which is asked about by itself.
  bool accept(
    ReceivePreferencesService receivePrefs,
    String destinationDirectory,
    DuplicateNamePolicy duplicatePolicy,
  ) {
    if (!controller._webRTCManager.isIncomingOfferCurrent(
      transferSessionId: transferSessionId,
      transferId: transferId,
      fileName: fileName,
      size: size,
      relativePath: relativePath ?? '',
    )) {
      return false;
    }
    setPlan(receivePrefs, destinationDirectory, duplicatePolicy);
    controller._webRTCManager.acceptIncomingTransfer(
      transferSessionId: transferSessionId,
      transferId: transferId,
      fileName: fileName,
      size: size,
      relativePath: relativePath ?? '',
    );
    return true;
  }

  /// Ends a waiting card (see [keepPending]) whose file is gone.
  void showGone() {
    final hasCard = controller._activeRemoteTransfers
        .any((transfer) => transfer.id == transferId);
    // A new offer that reuses the id owns the card now.
    if (!hasCard ||
        controller._webRTCManager.isIncomingOfferCurrent(
          transferSessionId: transferSessionId,
          transferId: transferId,
        )) {
      return;
    }
    controller._updateTransfer(
      transferId,
      status: 'Cancelled',
      phase: TransferUiPhase.cancelled,
    );
    controller._setTransferActions(transferId);
    controller._scheduleTransferCleanup(transferId);
  }

  /// Asks again, e.g. after the chosen folder turned out to be too small.
  Future<void> promptAgain() => _handleRemoteShareAcceptDialog(
        controller,
        fileName: fileName,
        senderId: senderId,
        size: size,
        transferId: transferId,
        remoteUserId: remoteUserId,
        relativePath: relativePath,
        sha256: sha256,
        transferSessionId: transferSessionId,
      );

  void reject() => controller._webRTCManager.rejectIncomingTransfer(
      transferSessionId: transferSessionId, transferId: transferId);

  /// Only an explicit Decline rejects. A dismiss leaves the offer pending
  /// with a Review/Decline card, like friend requests.
  void handleNoDecision({required bool declined, required bool senderGone}) {
    if (declined) {
      reject();
    } else if (!senderGone) {
      keepPending();
    }
  }

  /// Leaves a dismissed offer pending: a waiting card the receiver can reopen
  /// (Review) or reject (Decline). Nothing is sent to the sender.
  void keepPending() {
    final id = transferId.isNotEmpty ? transferId : 'remote_offer:$senderId';
    controller._addTransfer(ActiveTransfer(
      id: id,
      fileName: fileName,
      status: AppCopy.text('uiWaitingForYourDecision'),
      progress: 0.0,
      isDownload: true,
      targetLabel: senderLabel,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.waiting,
    ));
    controller._setTransferActions(
      id,
      primaryLabel: AppCopy.text('uiReview'),
      primaryAction: () => unawaited(promptAgain()),
      secondaryLabel: AppCopy.text('uicb4844e6'),
      secondaryAction: () {
        reject();
        controller._updateTransfer(
          id,
          status: 'Rejected',
          phase: TransferUiPhase.cancelled,
        );
        controller._setTransferActions(id);
        controller._scheduleTransferCleanup(id);
      },
    );
  }

  /// Shows the receiver the incoming file. A null decision means the sender
  /// cancelled first ([senderGone]), Decline was tapped ([declined]), or the
  /// dialog was dismissed (neither).
  Future<({TransferAcceptDecision? decision, bool declined, bool senderGone})>
      ask(
    ReceivePreferencesService receivePrefs,
    String initialDirectory,
    StorageHealthResult initialHealth,
  ) async {
    // The sender cancelling finalizes this transfer id before it starts.
    final offer = TransferOfferWatch()
      ..watchListener<WebRTCTransferFinalization>(
        add: controller._webRTCManager.addTransferFinalizedListener,
        remove: controller._webRTCManager.removeTransferFinalizedListener,
        isGoneEvent: (finalization) => finalization.transferId == transferId,
      );
    var declined = false;
    final decision = await TransferAcceptDialog.show(
      titleText: AppCopy.text('uia20e7220'),
      senderLabel: senderLabel,
      summaryName: fileName,
      sizeLabel: FileSizeFormatter.format(size),
      fileOptions: [
        TransferAcceptFileOption(
          id: transferId,
          name: fileName,
          size: size,
          relativePath: relativePath,
          sha256: sha256,
        ),
      ],
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: receivePrefs.duplicatePolicy,
      availableBytes: initialHealth.availableBytes,
      dismissWhen: offer.gone,
      onDeclined: () => declined = true,
    );
    final senderGone = offer.isGone;
    offer.dispose();
    return (decision: decision, declined: declined, senderGone: senderGone);
  }

  /// Adds the download to the live list and starts watching its runtime
  /// state; returns the id it is tracked under.
  String trackDownload() {
    final effectiveId = transferId.isNotEmpty
        ? transferId
        : DateTime.now().millisecondsSinceEpoch.toString();
    controller._currentTransferId = effectiveId;
    controller._addTransfer(ActiveTransfer(
      id: effectiveId,
      fileName: fileName,
      status: 'Downloading…',
      progress: 0.0,
      isDownload: true,
      targetLabel: senderLabel,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.transferring,
    ));
    final senderUid = remoteUserId;
    if (senderUid != null) {
      controller._transferRuntimeOwners[effectiveId] = senderUid;
      controller._watchTransferRuntime(
        transferId: effectiveId,
        senderUid: senderUid,
      );
      unawaited(controller._progressService.markReceiverAccepted(
        senderUid: senderUid,
        transferId: effectiveId,
      ));
    }
    controller._setLiveCancelAction(effectiveId);
    return effectiveId;
  }
}

String _remoteSenderLabel(
  _RemoteShareStateMixin controller,
  String deviceId, {
  String? remoteUserId,
}) {
  final myUid = controller._authService.currentUser?.uid;
  if (remoteUserId != null &&
      remoteUserId.isNotEmpty &&
      remoteUserId != myUid) {
    // Another account: its name is its own choice, and its device id must not
    // be looked up among this user's devices.
    final friend = controller._friendsService.friends
        .firstWhereOrNull((f) => f.friendUserId == remoteUserId);
    return sanitizeSenderLabel(friend?.friendDisplayName,
        senderId: remoteUserId);
  }
  final device = controller._deviceService.myDevices
      .firstWhereOrNull((d) => d.id == deviceId);
  final deviceName = device?.name.trim() ?? '';
  if (deviceName.isNotEmpty) return deviceName;
  final shortId = deviceId.length > 5 ? deviceId.substring(0, 5) : deviceId;
  return 'Device • $shortId';
}

void _announceTrustedAutoAccept(String fileName, String senderLabel) {
  final ctx = Zap.context;
  if (ctx == null) {
    AppToast.loading(AppCopy.text('uiddec938b', [(fileName).toString()]));
    return;
  }
  ScaffoldMessenger.maybeOf(ctx)
    ?..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 4),
        content: Text(AppCopy.text('ui1cae4d3b', [(senderLabel).toString()])),
      ),
    );
}
