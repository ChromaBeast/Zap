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
  final files = request.files.isNotEmpty
      ? request.files
      : [
          TransferRequestFile(
            fileName: request.fileName ?? 'Incoming file',
            fileSize: request.fileSize ?? 0,
            senderTransferId: request.senderTransferId,
          ),
        ];
  final totalSize = files.fold<int>(0, (sum, file) => sum + file.fileSize);
  final initialDirectory = await receivePrefs.initialDirectory();
  final initialHealth = await storageHealth.checkIncomingCapacity(
    directoryPath: initialDirectory,
    bytesNeeded: totalSize,
  );
  if (receivePrefs.shouldAutoAcceptFriend(request.senderId) &&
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
                transferId: file.senderTransferId,
                relativePath: file.relativePath,
                sha256: file.sha256,
              ),
            )
            .toList(growable: false),
      ),
    );
    controller._handledRequestIds.add(request.id);
    controller._update(
      requestTransferId,
      status: 'Connecting to sender…',
      detail: controller._requestDetail(request),
      phase: TransferUiPhase.preparing,
    );
    controller._setActions(requestTransferId);
    AppToast.success(
      'Receiving from ${request.senderName ?? 'your trusted friend'}',
      detail: 'Using your saved receive defaults.',
    );
    await controller._acceptRequest(request, acceptedFiles: files);
    return;
  }
  final quickAccept = receivePrefs.quickAccept;
  final TransferAcceptDecision? decision;
  if (quickAccept) {
    decision = TransferAcceptDecision(
      acceptedFileIds: files
          .map((file) => file.senderTransferId ?? file.fileName)
          .toList(growable: false),
      destinationDirectory: initialDirectory,
      duplicatePolicy: receivePrefs.duplicatePolicy,
      rememberSenderTrust: false,
    );
  } else {
    decision = await TransferAcceptDialog.show(
      titleText: files.length > 1 ? 'Incoming files' : 'Incoming file',
      senderLabel: 'From ${request.senderName ?? 'Someone'}',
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
          : 'Always accept from ${request.senderName ?? 'this friend'}',
      initialRememberSender: receivePrefs.isFriendTrusted(request.senderId),
    );
  }
  if (decision == null) {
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
    await controller._requestService.rejectRequest(request.id).whenComplete(() {
      controller._requestActionsInFlight.remove(request.id);
      controller._transfers.remove(requestTransferId);
    });
    return;
  }

  final actualDecision = decision;

  if (request.senderId != null) {
    receivePrefs.setFriendAutoAccept(
      request.senderId!,
      actualDecision.rememberSenderTrust,
    );
    if (actualDecision.rememberSenderTrust && !receivePrefs.silentReceiveTrusted) {
      receivePrefs.updateDefaults(silentReceiveTrusted: true);
    }
  }

  final selectedFiles = files.where((file) {
    final id = file.senderTransferId ?? file.fileName;
    return actualDecision.acceptedFileIds.contains(id);
  }).toList(growable: false);
  final selectedBytes =
      selectedFiles.fold<int>(0, (sum, file) => sum + file.fileSize);
  final storageResult = await storageHealth.checkIncomingCapacity(
    directoryPath: actualDecision.destinationDirectory,
    bytesNeeded: selectedBytes,
  );
  if (!storageResult.writable || !storageResult.enoughSpace) {
    AppToast.error(
      'Not enough storage',
      detail:
          storageResult.errorMessage ?? 'Choose another folder and try again.',
    );
    unawaited(_promptFriendShareRequestAcceptance(controller, request));
    return;
  }

  receivePrefs.setPendingPlan(
    PendingReceivePlan(
      destinationDirectory: actualDecision.destinationDirectory,
      duplicatePolicy: actualDecision.duplicatePolicy,
      files: selectedFiles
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
  controller._handledRequestIds.add(request.id);
  controller._update(
    requestTransferId,
    status: 'Connecting to sender…',
    detail: controller._requestDetail(request),
    phase: TransferUiPhase.preparing,
  );
  controller._setActions(requestTransferId);
  await controller._acceptRequest(request, acceptedFiles: selectedFiles);
}
