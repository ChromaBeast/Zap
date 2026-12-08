part of 'nearby_native_transport_service.dart';

extension NearbyNativeTransportServiceIncomingAccept
    on NearbyNativeTransportService {
  /// Answers the accept prompt in tests, in place of the dialog.
  @visibleForTesting
  static Future<TransferAcceptDecision?> Function(
      TransferAcceptFileOption file)? debugAcceptPrompt;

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

    // Nearby Connections accepts any endpoint, and the uid comes from the
    // sender's own file_meta, so it is only a claim. Nothing is saved
    // unasked: the user approves a device once per connection, and a
    // claimed identity is never remembered as trusted.
    if (admission.shouldReject || admission.shouldNotifyForClaim) {
      return null;
    }
    final approved = _approvedEndpoints[meta.endpointId];
    if (approved != null) {
      final health = await storageHealth.checkIncomingCapacity(
        directoryPath: approved.destinationDirectory,
        bytesNeeded: meta.size,
      );
      if (health.writable && health.enoughSpace) {
        receivePrefs.setPendingPlan(_planFor(meta, approved));
        return approved;
      }
    }

    final decision = await _promptNearbyAcceptance(
      meta,
      receivePrefs: receivePrefs,
      senderLabel: senderLabel,
      initialDirectory: initialDirectory,
      availableBytes: initialHealth.availableBytes,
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
        AppCopy.text('ui708f6d67'),
        detail: finalHealth.errorMessage ?? AppCopy.text('ui9a8f1dc1'),
      );
      return _acceptIncomingTransfer(meta, receivePrefs: receivePrefs);
    }

    final accepted = _AcceptedIncomingNearbyTransfer(
      destinationDirectory: decision.destinationDirectory,
      duplicatePolicy: decision.duplicatePolicy,
    );
    _approvedEndpoints[meta.endpointId] = accepted;
    receivePrefs.setPendingPlan(_planFor(meta, accepted));
    return accepted;
  }

  Future<TransferAcceptDecision?> _promptNearbyAcceptance(
    _IncomingNearbyMeta meta, {
    required ReceivePreferencesService receivePrefs,
    required String senderLabel,
    required String initialDirectory,
    required int? availableBytes,
  }) async {
    final offer = TransferOfferWatch();
    _pendingAcceptOffers[meta.payloadId] = offer;
    final option = TransferAcceptFileOption(
      id: meta.transferId,
      name: meta.fileName,
      size: meta.size,
      relativePath: meta.relativePath,
      sha256: meta.sha256,
    );
    final decision = await (debugAcceptPrompt?.call(option) ??
        TransferAcceptDialog.show(
          titleText: AppCopy.text('ui2a951d42'),
          senderLabel: senderLabel,
          summaryName: meta.fileName,
          sizeLabel: '${(meta.size / (1024 * 1024)).toStringAsFixed(2)} MB',
          fileOptions: [option],
          initialDirectory: initialDirectory,
          initialDuplicatePolicy: receivePrefs.duplicatePolicy,
          availableBytes: availableBytes,
          dismissWhen: offer.gone,
        ));
    if (identical(_pendingAcceptOffers[meta.payloadId], offer)) {
      _pendingAcceptOffers.remove(meta.payloadId);
    }
    offer.dispose();
    return decision;
  }

  PendingReceivePlan _planFor(
    _IncomingNearbyMeta meta,
    _AcceptedIncomingNearbyTransfer accepted,
  ) =>
      PendingReceivePlan(
        destinationDirectory: accepted.destinationDirectory,
        duplicatePolicy: accepted.duplicatePolicy,
        files: [
          ReceiveFilePlan(
            fileName: meta.fileName,
            size: meta.size,
            transferId: meta.transferId,
            relativePath: meta.relativePath,
            sha256: meta.sha256,
          ),
        ],
      );
}
