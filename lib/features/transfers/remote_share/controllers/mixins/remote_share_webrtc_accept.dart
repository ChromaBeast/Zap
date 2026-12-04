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
  final myUid = controller._authService.currentUser?.uid;
  final senderLabel = _remoteSenderLabel(
    controller,
    senderId,
    remoteUserId: remoteUserId,
  );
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
    controller._webRTCManager.acceptIncomingTransfer(
        transferSessionId: transferSessionId, transferId: transferId);
    _announceTrustedAutoAccept(fileName, senderLabel);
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
    controller._webRTCManager.rejectIncomingTransfer(
        transferSessionId: transferSessionId, transferId: transferId);
    Zap.log(
      'RemoteShare: rejected incoming transfer by admission policy '
      '(${admission.reason})',
    );
    return;
  }
  // The sender cancelling finalizes this transfer id before it starts.
  final offer = TransferOfferWatch()
    ..watchListener<WebRTCTransferFinalization>(
      add: controller._webRTCManager.addTransferFinalizedListener,
      remove: controller._webRTCManager.removeTransferFinalizedListener,
      isGoneEvent: (finalization) => finalization.transferId == transferId,
    );
  final decision = await TransferAcceptDialog.show(
    titleText: AppCopy.text('uia20e7220'),
    senderLabel: senderLabel,
    summaryName: fileName,
    sizeLabel: _humanFileSize(size),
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
  );
  final senderGone = offer.isGone;
  offer.dispose();
  if (decision == null) {
    if (!senderGone) {
      controller._webRTCManager.rejectIncomingTransfer(
          transferSessionId: transferSessionId, transferId: transferId);
    }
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
    unawaited(_handleRemoteShareAcceptDialog(
      controller,
      fileName: fileName,
      senderId: senderId,
      size: size,
      transferId: transferId,
      remoteUserId: remoteUserId,
      relativePath: relativePath,
      sha256: sha256,
      transferSessionId: transferSessionId,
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
  controller._webRTCManager.acceptIncomingTransfer(
      transferSessionId: transferSessionId, transferId: transferId);
  AppToast.loading(AppCopy.text('uiddec938b', [(fileName).toString()]));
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
      status: 'Receiving on this device…',
      detail: AppCopy.text('ui9396bdf6'),
      stage: TransferNotificationStage.transferring,
    );
  }
}

String _remoteSenderLabel(
  _RemoteShareStateMixin controller,
  String deviceId, {
  String? remoteUserId,
}) {
  if (remoteUserId != null && remoteUserId.isNotEmpty) {
    final friend = controller._friendsService.friends
        .firstWhereOrNull((f) => f.friendUserId == remoteUserId);
    final displayName = friend?.friendDisplayName.trim() ?? '';
    if (displayName.isNotEmpty) return displayName;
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

String _humanFileSize(int bytes) {
  if (bytes <= 0) return '0 B';
  const units = ['B', 'KB', 'MB', 'GB', 'TB'];
  var i = 0;
  var size = bytes.toDouble();
  while (size >= 1024 && i < units.length - 1) {
    size /= 1024;
    i++;
  }
  final formatted = size == size.truncateToDouble()
      ? size.toInt().toString()
      : size.toStringAsFixed(1);
  return '$formatted ${units[i]}';
}
