part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceIncomingAccept
    on NearbyNativeTransportService {
  Future<_AcceptedIncomingNearbyTransfer?> _acceptIncomingTransfer(
    _IncomingNearbyMeta meta, {
    required ReceivePreferencesService receivePrefs,
  }) async {
    final myUid = _authService.currentUser?.uid;
    final senderUid = meta.senderUid;
    final senderLabel = _peerCache[meta.endpointId]?.displayName ??
        meta.senderDeviceId ??
        'Nearby Device';
    final storageHealth = Zap.find<StorageHealthService>();
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: meta.size,
    );
    final admission = TransferAdmissionService.resolve().evaluateIncoming(
      senderUid: senderUid,
      recipientUid: myUid,
      currentDeviceId: _deviceService.currentDeviceId,
      allowTrustedFriendAutoAccept: true,
    );
    final isSameAccount =
        senderUid != null && myUid != null && senderUid == myUid;

    if (admission.shouldAutoAccept &&
        initialHealth.writable &&
        initialHealth.enoughSpace) {
      receivePrefs.setPendingPlan(
        PendingReceivePlan(
          destinationDirectory: initialDirectory,
          duplicatePolicy: receivePrefs.duplicatePolicy,
          files: [
            ReceiveFilePlan(
              fileName: meta.fileName,
              size: meta.size,
              transferId: meta.transferId,
              relativePath: meta.relativePath,
              sha256: meta.sha256,
            ),
          ],
        ),
      );
      return _AcceptedIncomingNearbyTransfer(
        destinationDirectory: initialDirectory,
        duplicatePolicy: receivePrefs.duplicatePolicy,
      );
    }

    if (admission.shouldReject || admission.shouldNotifyForClaim) {
      return null;
    }

    final decision = await TransferAcceptDialog.show(
      titleText: 'Incoming nearby file',
      senderLabel: senderLabel,
      summaryName: meta.fileName,
      sizeLabel: '${(meta.size / (1024 * 1024)).toStringAsFixed(2)} MB',
      fileOptions: [
        TransferAcceptFileOption(
          id: meta.transferId,
          name: meta.fileName,
          size: meta.size,
          relativePath: meta.relativePath,
          sha256: meta.sha256,
        ),
      ],
      initialDirectory: initialDirectory,
      initialDuplicatePolicy: receivePrefs.duplicatePolicy,
      availableBytes: initialHealth.availableBytes,
      rememberSenderLabel: senderUid == myUid || senderUid == null
          ? null
          : 'Always auto-accept from this sender',
    );
    if (decision == null ||
        !decision.acceptedFileIds.contains(meta.transferId)) {
      return null;
    }

    final finalHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: decision.destinationDirectory,
      bytesNeeded: meta.size,
    );
    if (!finalHealth.writable || !finalHealth.enoughSpace) {
      AppToast.error(
        'Not enough storage',
        detail:
            finalHealth.errorMessage ?? 'Choose another folder and try again.',
      );
      return _acceptIncomingTransfer(meta, receivePrefs: receivePrefs);
    }

    if (!isSameAccount &&
        senderUid != null &&
        senderUid.trim().isNotEmpty &&
        decision.rememberSenderTrust) {
      receivePrefs.setFriendAutoAccept(senderUid, true);
    }

    receivePrefs.setPendingPlan(
      PendingReceivePlan(
        destinationDirectory: decision.destinationDirectory,
        duplicatePolicy: decision.duplicatePolicy,
        files: [
          ReceiveFilePlan(
            fileName: meta.fileName,
            size: meta.size,
            transferId: meta.transferId,
            relativePath: meta.relativePath,
            sha256: meta.sha256,
          ),
        ],
      ),
    );
    return _AcceptedIncomingNearbyTransfer(
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
    );
  }
}
