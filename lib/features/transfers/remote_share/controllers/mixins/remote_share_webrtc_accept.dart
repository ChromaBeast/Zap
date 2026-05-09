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
}) async {
  final receivePrefs = Zap.find<ReceivePreferencesService>();
  final storageHealth = Zap.find<StorageHealthService>();
  final initialDirectory = await receivePrefs.initialDirectory();
  final initialHealth = await storageHealth.checkIncomingCapacity(
    directoryPath: initialDirectory,
    bytesNeeded: size,
  );
  final myUid = controller._authService.currentUser?.uid;
  final admission = TransferAdmissionService.resolve().evaluateIncoming(
    senderUid: remoteUserId,
    recipientUid: myUid,
    currentDeviceId: controller._deviceService.currentDeviceId,
    allowTrustedFriendAutoAccept: true,
  );
  if (admission.shouldAutoAccept &&
      initialHealth.writable &&
      initialHealth.enoughSpace) {
    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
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
    controller._webRTCManager.acceptIncomingTransfer();
    AppToast.loading('Downloading $fileName...');
    final effectiveId = transferId.isNotEmpty
        ? transferId
        : DateTime.now().millisecondsSinceEpoch.toString();
    controller._currentTransferId = effectiveId;
    controller._addTransfer(ActiveTransfer(
      id: effectiveId,
      fileName: fileName,
      status: 'Downloading...',
      progress: 0.0,
      isDownload: true,
      targetLabel: senderId,
      batchIndex: 1,
      batchCount: 1,
      phase: TransferUiPhase.transferring,
    ));
    final acceptedSenderUid = remoteUserId;
    if (acceptedSenderUid != null) {
      controller._transferRuntimeOwners[effectiveId] = acceptedSenderUid;
      controller._watchTransferRuntime(
        transferId: effectiveId,
        senderUid: acceptedSenderUid,
      );
      unawaited(controller._progressService.markReceiverAccepted(
        senderUid: acceptedSenderUid,
        transferId: effectiveId,
      ));
    }
    controller._setLiveCancelAction(effectiveId);
    return;
  }
  if (remoteUserId != null &&
      (admission.shouldReject || admission.shouldNotifyForClaim)) {
    controller._webRTCManager.rejectIncomingTransfer();
    Zap.log(
      'RemoteShare: rejected incoming transfer by admission policy '
      '(${admission.reason})',
    );
    return;
  }
  final decision = await TransferAcceptDialog.show(
    titleText: 'Incoming File Request',
    senderLabel: 'Device: $senderId',
    summaryName: fileName,
    sizeLabel: '${(size / 1024 / 1024).toStringAsFixed(2)} MB',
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
  );
  if (decision == null) {
    controller._webRTCManager.rejectIncomingTransfer();
    return;
  }

  final storageResult = await storageHealth.checkIncomingCapacity(
    directoryPath: decision.destinationDirectory,
    bytesNeeded: size,
  );
  if (!storageResult.writable || !storageResult.enoughSpace) {
    AppToast.error(
      'Not enough storage',
      detail:
          storageResult.errorMessage ?? 'Choose another folder and try again.',
    );
    unawaited(_handleRemoteShareAcceptDialog(
      controller,
      fileName: fileName,
      senderId: senderId,
      size: size,
      transferId: transferId,
      relativePath: relativePath,
      sha256: sha256,
    ));
    return;
  }

  receivePrefs.setPendingPlan(
    PendingReceivePlan(
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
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
  controller._webRTCManager.acceptIncomingTransfer();
  AppToast.loading('Downloading $fileName...');
  final effectiveId = transferId.isNotEmpty
      ? transferId
      : DateTime.now().millisecondsSinceEpoch.toString();
  controller._currentTransferId = effectiveId;
  controller._addTransfer(ActiveTransfer(
    id: effectiveId,
    fileName: fileName,
    status: 'Downloading...',
    progress: 0.0,
    isDownload: true,
    targetLabel: senderId,
    batchIndex: 1,
    batchCount: 1,
    phase: TransferUiPhase.transferring,
  ));
  if (remoteUserId != null) {
    controller._transferRuntimeOwners[effectiveId] = remoteUserId;
    controller._watchTransferRuntime(
      transferId: effectiveId,
      senderUid: remoteUserId,
    );
    unawaited(controller._progressService.markReceiverAccepted(
      senderUid: remoteUserId,
      transferId: effectiveId,
    ));
  }
  controller._setLiveCancelAction(effectiveId);
  if (Zap.isRegistered<NotificationService>()) {
    Zap.find<NotificationService>().showTransferStartedNotification(
      transferId: effectiveId,
      fileName: fileName,
      isDownload: true,
      status: 'Receiving on this device...',
      detail: 'Saving to your selected folder.',
      stage: TransferNotificationStage.transferring,
    );
  }
}
