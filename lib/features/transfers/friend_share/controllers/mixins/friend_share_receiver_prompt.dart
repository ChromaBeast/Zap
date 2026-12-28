part of '../friend_share_workflow.dart';

extension FriendShareReceiverPrompt on FriendShareWorkflow {
  Future<void> _promptRequestAcceptance(TransferRequest request) {
    return _promptFriendShareRequestAcceptance(this, request);
  }
}

Future<void> _promptFriendShareRequestAcceptance(
  FriendShareWorkflow controller,
  TransferRequest request,
) async {
  final requestTransferId = controller._requestTransferId(request.id);
  final receivePrefs = Zap.find<ReceivePreferencesService>();
  final storageHealth = Zap.find<StorageHealthService>();
  final files = _filesOfRequest(request);
  final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
  final initialDirectory = await receivePrefs.initialDirectory();
  final initialHealth = await storageHealth.checkIncomingCapacity(
    directoryPath: initialDirectory,
    bytesNeeded: totalSize,
  );
  if (receivePrefs.shouldAutoAcceptFriend(request.senderId) &&
      _friendFilesSafeToAutoAccept(files) &&
      initialHealth.writable &&
      initialHealth.enoughSpace &&
      _withinAutoAcceptAllowance(receivePrefs, request, files)) {
    _setFriendReceivePlan(
      receivePrefs,
      initialDirectory,
      receivePrefs.duplicatePolicy,
      files,
    );
    _markFriendRequestAccepting(controller, request, requestTransferId);
    AppToast.success(
      AppCopy.text('ui8abd0241', [
        sanitizeSenderLabel(request.senderName, senderId: request.senderId),
      ]),
      detail: AppCopy.text('ui38a50b10'),
    );
    await controller._acceptRequest(request, acceptedFiles: files);
    return;
  }
  final (:decision, :senderGone, :declined) = await _decideFriendShareRequest(
    controller,
    request,
    receivePrefs,
    files,
    initialDirectory,
    initialHealth,
  );
  if (decision == null && senderGone) {
    // Nothing to decline: the sender withdrew it or it expired.
    controller._handledRequestIds.add(request.id);
    controller._transfers.remove(requestTransferId);
    return;
  }
  if (decision == null && declined) {
    await _declineFriendShareRequest(controller, request, requestTransferId);
    return;
  }
  if (decision == null) {
    // Dismissed without choosing: keep the request pending and re-promptable.
    controller._upsertPendingRequestCard(request);
    return;
  }

  await _acceptFriendShareDecision(
    controller,
    request,
    decision,
    files,
    receivePrefs,
    storageHealth,
  );
}

Future<void> _acceptFriendShareDecision(
  FriendShareWorkflow controller,
  TransferRequest request,
  TransferAcceptDecision decision,
  List<TransferRequestFile> files,
  ReceivePreferencesService receivePrefs,
  StorageHealthService storageHealth,
) async {
  final requestTransferId = controller._requestTransferId(request.id);
  if (request.senderId != null) {
    receivePrefs.setFriendAutoAccept(
      request.senderId!,
      decision.rememberSenderTrust,
    );
  }

  final selectedFiles = files.where((file) {
    final id = file.senderTransferId ?? file.fileName;
    return decision.acceptedFileIds.contains(id);
  }).toList(growable: false);
  final selectedBytes =
      selectedFiles.fold<int>(0, (sum, file) => sum + file.fileSize);
  final storageResult = await storageHealth.checkIncomingCapacity(
    directoryPath: decision.destinationDirectory,
    bytesNeeded: selectedBytes,
  );
  if (!storageResult.writable || !storageResult.enoughSpace) {
    AppToast.error(
      AppCopy.text('ui708f6d67'),
      detail: storageRejectionDetail(
        decision.destinationDirectory,
        writable: storageResult.writable,
      ),
    );
    unawaited(_promptFriendShareRequestAcceptance(controller, request));
    return;
  }

  _setFriendReceivePlan(
    receivePrefs,
    decision.destinationDirectory,
    decision.duplicatePolicy,
    selectedFiles,
  );
  _markFriendRequestAccepting(controller, request, requestTransferId);
  await controller._acceptRequest(request, acceptedFiles: selectedFiles);
}

void _setFriendReceivePlan(
  ReceivePreferencesService receivePrefs,
  String destinationDirectory,
  DuplicateNamePolicy duplicatePolicy,
  List<TransferRequestFile> files,
) {
  receivePrefs.setPendingPlan(
    PendingReceivePlan(
      destinationDirectory: destinationDirectory,
      duplicatePolicy: duplicatePolicy,
      files: files
          .map(
            (file) => ReceiveFilePlan(
              fileName: file.fileName,
              size: file.fileSize,
              transferId: file.senderTransferId,
              relativePath: file.relativePath,
              sha256: file.sha256,
            ),
          )
          .toList(growable: false),
    ),
  );
}

void _markFriendRequestAccepting(
  FriendShareWorkflow controller,
  TransferRequest request,
  String requestTransferId,
) {
  controller._handledRequestIds.add(request.id);
  controller._update(
    requestTransferId,
    status: 'Connecting to sender…',
    detail: controller._requestDetail(request),
    phase: TransferUiPhase.preparing,
  );
  controller._setActions(requestTransferId);
}

List<TransferRequestFile> _filesOfRequest(TransferRequest request) =>
    request.files.isNotEmpty
        ? request.files
        : [
            TransferRequestFile(
              fileName: request.fileName ?? AppCopy.text('uiaf565765'),
              fileSize: request.fileSize ?? 0,
              senderTransferId: request.senderTransferId,
            ),
          ];

/// Counts [files] against what the sender may send unasked in an hour.
bool _withinAutoAcceptAllowance(
  ReceivePreferencesService receivePrefs,
  TransferRequest request,
  List<TransferRequestFile> files,
) =>
    receivePrefs.autoAcceptLedger.tryReserve(
      request.senderId ?? '',
      fileCount: files.length,
      totalBytes: files.fold<int>(0, (sum, file) => sum + file.fileSize),
    );

bool _friendFilesSafeToAutoAccept(List<TransferRequestFile> files) =>
    AutoAcceptGuard.canAutoAccept(
      fileNames: files.map((file) => file.fileName),
      totalBytes: files.fold<int>(0, (sum, file) => sum + file.fileSize),
    );

/// The receiver's choice for the request: quick-accept builds it from the
/// defaults (unless the files look risky or large), otherwise the dialog
/// asks. A null decision with [senderGone] means the sender withdrew first;
/// with [declined] the receiver tapped Decline; otherwise it was dismissed.
Future<({TransferAcceptDecision? decision, bool senderGone, bool declined})>
    _decideFriendShareRequest(
  FriendShareWorkflow controller,
  TransferRequest request,
  ReceivePreferencesService receivePrefs,
  List<TransferRequestFile> files,
  String initialDirectory,
  StorageHealthResult initialHealth,
) async {
  if (receivePrefs.quickAccept &&
      _friendFilesSafeToAutoAccept(files) &&
      _withinAutoAcceptAllowance(receivePrefs, request, files)) {
    return (
      decision: TransferAcceptDecision(
        acceptedFileIds: files
            .map((file) => file.senderTransferId ?? file.fileName)
            .toList(growable: false),
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
        rememberSenderTrust: false,
      ),
      senderGone: false,
      declined: false,
    );
  }
  final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
  final offer = _watchFriendShareOffer(controller, request);
  var declined = false;
  final decision = await TransferAcceptDialog.show(
    titleText: files.length > 1
        ? AppCopy.text('ui1aeb17a2')
        : AppCopy.text('uiaf565765'),
    senderLabel: AppCopy.text('uiTransferFromSender', [
      sanitizeSenderLabel(
        request.senderName,
        senderId: request.senderId,
        fallback: AppCopy.text('uiSomeone'),
      ),
    ]),
    summaryName: controller._requestSummaryName(request),
    sizeLabel: FileSizeFormatter.format(totalSize),
    fileOptions: files
        .map(
          (file) => TransferAcceptFileOption(
            id: file.senderTransferId ?? file.fileName,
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
    rememberSenderLabel: request.senderId == null
        ? null
        : AppCopy.text('uiAlwaysAcceptFrom', [
            sanitizeSenderLabel(
              request.senderName,
              fallback: AppCopy.text('uiThisFriend'),
            ),
          ]),
    initialRememberSender: receivePrefs.isFriendTrusted(request.senderId),
    dismissWhen: offer.gone,
    onDeclined: () => declined = true,
  );
  final senderGone = offer.isGone;
  offer.dispose();
  return (decision: decision, senderGone: senderGone, declined: declined);
}

Future<void> _declineFriendShareRequest(
  FriendShareWorkflow controller,
  TransferRequest request,
  String requestTransferId,
) async {
  if (!controller._requestActionsInFlight.add(request.id)) {
    return;
  }
  controller._handledRequestIds.add(request.id);
  controller._update(
    requestTransferId,
    status: 'Declining…',
    detail: controller._requestDetail(request),
    phase: TransferUiPhase.cancelled,
  );
  controller._setActions(requestTransferId);
  var failed = false;
  try {
    await controller._requestService.rejectRequest(request.id);
  } catch (error) {
    failed = true;
    Zap.log('FriendShare: failed to decline request: $error');
    AppToast.error(
      AppCopy.text('uiDeclineFailed'),
      detail: ErrorFeedbackMapper.toastDetail(error),
    );
  } finally {
    controller._requestActionsInFlight.remove(request.id);
    if (failed) {
      // Still pending on the server: bring the card back so it can be retried.
      controller._handledRequestIds.remove(request.id);
      controller._upsertPendingRequestCard(request);
    } else {
      controller._transfers.remove(requestTransferId);
    }
  }
}

/// Closes the accept dialog when the request record leaves "pending"
/// (sender cancelled, claimed elsewhere) or its expiry passes.
TransferOfferWatch _watchFriendShareOffer(
  FriendShareWorkflow controller,
  TransferRequest request,
) {
  final offer = TransferOfferWatch()..expireAt(request.expiresAt);
  final recipientUid =
      request.recipientUid ?? controller._authService.currentUser?.uid;
  if (recipientUid != null) {
    offer.watch<TransferRequest?>(
      controller._requestService.watchRequest(recipientUid, request.id),
      (next) => next == null || !next.isPending,
    );
  }
  return offer;
}
