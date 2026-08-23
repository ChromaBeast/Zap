part of '../local_share_workflow.dart';

mixin _LocalShareReceiverMixin on _LocalShareStateMixin {
  Future<void> _showAcceptDialog(
      String fileName, String deviceId, int size, String transferId) async {
    final receivePrefs = Zap.find<ReceivePreferencesService>();
    final automation = Zap.find<TransferAutomationService>();
    final storageHealth = Zap.find<StorageHealthService>();
    final initialDirectory = await receivePrefs.initialDirectory();
    final senderDevice = _deviceService.myDevices.firstWhereOrNull(
      (device) => device.id == deviceId,
    );
    final senderLabel = senderDevice?.name ?? deviceId;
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
    if (autoPlan?.autoAccept == true &&
        initialHealth.writable &&
        initialHealth.enoughSpace) {
      receivePrefs.setPendingPlan(
        PendingReceivePlan(
          destinationDirectory: effectiveInitialDirectory,
          duplicatePolicy: receivePrefs.duplicatePolicy,
          files: [
            ReceiveFilePlan(
              fileName: fileName,
              size: size,
              transferId: transferId,
            ),
          ],
        ),
      );
      _webRTCManager.acceptIncomingTransfer();
      _update(
        transferId,
        status: 'Downloading...',
        phase: TransferUiPhase.transferring,
      );
      _setLiveCancelAction(transferId);
      AppToast.success(
        'Trusted device auto-accepted',
        detail: 'Saving to $effectiveInitialDirectory',
      );
      return;
    }
    if (receivePrefs.autoAcceptSameAccount &&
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
            ),
          ],
        ),
      );
      _webRTCManager.acceptIncomingTransfer();
      _update(
        transferId,
        status: 'Downloading...',
        phase: TransferUiPhase.transferring,
      );
      _setLiveCancelAction(transferId);
      AppToast.success(
        'Receiving from ${senderDevice?.name ?? deviceId}',
        detail: 'Using your saved receive defaults.',
      );
      return;
    }
    final quickAccept = receivePrefs.quickAccept;
    final TransferAcceptDecision? decision;
    if (quickAccept) {
      decision = TransferAcceptDecision(
        acceptedFileIds: [transferId],
        destinationDirectory: effectiveInitialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
        rememberSenderTrust: false,
      );
    } else {
      final sizeLabel = _humanFileSize(size);
      decision = await TransferAcceptDialog.show(
        titleText: 'Incoming File',
        senderLabel: 'Device: ${senderDevice?.name ?? deviceId}',
        summaryName: fileName,
        sizeLabel: sizeLabel,
        fileOptions: [
          TransferAcceptFileOption(
            id: transferId,
            name: fileName,
            size: size,
          ),
        ],
        initialDirectory: effectiveInitialDirectory,
        initialDuplicatePolicy: receivePrefs.duplicatePolicy,
        availableBytes: initialHealth.availableBytes,
      );
    }
    if (decision == null) {
      _webRTCManager.rejectIncomingTransfer();
      _update(
        transferId,
        status: 'Rejected',
        phase: TransferUiPhase.cancelled,
      );
      _scheduleCleanup(transferId);
      return;
    }

    final storageResult = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded: size,
    );
    if (!storageResult.writable || !storageResult.enoughSpace) {
      AppToast.error(
        'Not enough storage',
        detail: storageResult.errorMessage ??
            'Choose another folder and try again.',
      );
      unawaited(_showAcceptDialog(fileName, deviceId, size, transferId));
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
          ),
        ],
      ),
    );
    _webRTCManager.acceptIncomingTransfer();
    _update(
      transferId,
      status: 'Downloading...',
      phase: TransferUiPhase.transferring,
    );
    _setLiveCancelAction(transferId);
    AppToast.loading('Downloading $fileName...');
  }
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
