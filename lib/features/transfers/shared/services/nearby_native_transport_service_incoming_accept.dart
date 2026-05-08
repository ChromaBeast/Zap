part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceIncomingAccept on NearbyNativeTransportService {
  Future<_AcceptedIncomingNearbyTransfer?> _acceptIncomingTransfer(
    _IncomingNearbyMeta meta, {
    required ReceivePreferencesService receivePrefs,
  }) async {
    final myUid = _authService.currentUser?.uid;
    final senderUid = meta.senderUid;
    final senderLabel = _peerCache[meta.endpointId]?.displayName ??
        meta.senderDeviceId ??
        'Nearby Device';
    final storageHealth = AppResources.find<StorageHealthService>();
    final initialDirectory = await receivePrefs.initialDirectory();
    final initialHealth = await storageHealth.checkIncomingCapacity(
      directoryPath: initialDirectory,
      bytesNeeded: meta.size,
    );
    final isSameAccount =
        senderUid != null && myUid != null && senderUid == myUid;
    final autoAcceptTrusted =
        !isSameAccount && receivePrefs.shouldAutoAcceptFriend(senderUid);

    if ((isSameAccount &&
            receivePrefs.autoAcceptSameAccount &&
            initialHealth.writable &&
            initialHealth.enoughSpace) ||
        (autoAcceptTrusted &&
            initialHealth.writable &&
            initialHealth.enoughSpace)) {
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

    final decision = await TransferAcceptDialog.show(
      titleText: 'Incoming Nearby File',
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
      rememberSenderLabel: isSameAccount || senderUid == null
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
        detail: finalHealth.errorMessage ??
            'Choose another folder and try again.',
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
