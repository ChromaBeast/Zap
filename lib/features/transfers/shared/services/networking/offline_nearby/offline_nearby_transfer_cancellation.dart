part of 'offline_nearby_service.dart';

extension OfflineNearbyTransferCancellation on OfflineNearbyService {
  /// [TransferCancelRouter] entry: cancels [transferId] if it is a live
  /// transfer or an accepted incoming file of this service.
  Future<bool> _cancelOwnedTransfer(String transferId) async {
    final live =
        activeTransfers.any((t) => t.id == transferId && !t.phase.isTerminal);
    final accepted = _acceptedRequests.values
        .any((request) => request.files.containsKey(transferId));
    if (!live && !accepted) return false;
    await _cancelTransferById(transferId);
    return true;
  }

  Future<void> _cancelTransferById(String transferId) async {
    // 1. Try to find the transfer in activeTransfers and trigger its action if it has one.
    ActiveTransfer? transfer;
    for (final t in activeTransfers) {
      if (t.id == transferId) {
        transfer = t;
        break;
      }
    }
    if (transfer != null && transfer.action != null) {
      transfer.action!();
      return;
    }

    // 2. Fallback to incoming requests search if not in activeTransfers yet.
    for (final entry in _acceptedRequests.entries) {
      final accepted = entry.value;
      final file = accepted.files[transferId];
      if (file != null) {
        await _cancelNearbyIncomingTransfer(
          requestId: entry.key,
          accepted: accepted,
          file: file,
        );
        return;
      }
    }
  }

  void _markNearbyTransferUiCancelled(
    String transferId, {
    String? detail,
  }) {
    _updateTransfer(
      transferId,
      status: 'Cancelled',
      detail: detail ?? AppCopy.text('ui35eb80b5'),
      phase: TransferUiPhase.cancelled,
    );
    _clearNearbyTransferActions(transferId);
  }

  Future<void> _cancelNearbyTransferResponse({
    required OfflineNearbyPeer peer,
    required _OfflineNearbySecureSession session,
    required String requestId,
    required String transferId,
    required String actor,
    required String reason,
  }) async {
    final client = HttpClient();
    try {
      final request = await client.postUrl(
        Uri.http('${peer.address}:${peer.port}', '/nearby/cancel'),
      );
      _requestAuthHeaders(
        session,
        method: 'POST',
        path: '/nearby/cancel',
        transferId: transferId,
        detail: '$actor|$reason',
      ).forEach(request.headers.set);
      writeNearbyJson(request, {
        'requestId': requestId,
        'transferId': transferId,
        'actor': actor,
        'reason': reason,
      });
      await request.close();
    } catch (e) {
      Zap.log(
        'OfflineNearby: cancel request failed for '
        '${TransferDiagnosticsPolicy.publicId(transferId)}: $e',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<bool> _confirmNearbyCancellation(String fileName) async {
    // "Cancel all" already asked once for every row.
    if (BulkTransferCancel.confirmed) return true;
    final result = await Zap.dialog<bool>(
      AppConfirmDialog(
        titleText: AppCopy.text('uic48aaa77'),
        content: Text(
          AppCopy.text('ui4289de6b', [(fileName).toString()]),
        ),
        primaryLabel: AppCopy.text('ui5f355512'),
        onPrimary: () => Zap.back(result: true),
        secondaryLabel: AppCopy.text('ui76e862a'),
        onSecondary: () => Zap.back(result: false),
      ),
      barrierDismissible: false,
    );
    return result ?? false;
  }

  Future<void> _cancelNearbyIncomingTransfer({
    required String requestId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
  }) async {
    if (!await _confirmNearbyCancellation(file.fileName)) return;
    if (Zap.isDialogOpen ?? false) Zap.back();
    await _performNearbyIncomingCancel(
        requestId: requestId, accepted: accepted, file: file);
  }

  /// A streamed receive cleans up concurrently with the cancel path.
  Future<void> _deleteIfPresent(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on Object {
      // Already removed by the other cleanup.
    }
  }

  Future<void> _performNearbyIncomingCancel({
    required String requestId,
    required _OfflineNearbyAcceptedRequest accepted,
    required _OfflineNearbyRequestFile file,
  }) async {
    _markNearbyTransferCancelled(file.transferId);
    _markNearbyTransferUiCancelled(
      file.transferId,
      detail: AppCopy.text('uia9b0c64'),
    );
    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    await _deleteIfPresent(tempFile);
    Zap.find<ReceivePreferencesService>().completeTransfer(file.transferId);
    accepted.completeTransfer(file.transferId);
    if (accepted.isEmpty) {
      _acceptedRequests.remove(requestId);
      _secureSessions.remove(requestId);
    }
    await _logNearbyCancellationOnce(
      transferId: file.transferId,
      fileName: file.fileName,
      fileSize: file.fileSize,
      userOrDeviceName: accepted.senderLabel,
      isSender: false,
    );
    _scheduleTransferCleanup(file.transferId);
  }

  Future<void> _cancelNearbyOutgoingTransfer({
    required OfflineNearbyPeer peer,
    required _OfflineNearbySecureSession session,
    required String requestId,
    required _OfflineNearbyOutgoingFile desc,
  }) async {
    if (!await _confirmNearbyCancellation(desc.file.name)) return;
    if (Zap.isDialogOpen ?? false) Zap.back();
    await _performNearbyOutgoingCancel(
        peer: peer, session: session, requestId: requestId, desc: desc);
  }

  Future<void> _performNearbyOutgoingCancel({
    required OfflineNearbyPeer peer,
    required _OfflineNearbySecureSession session,
    required String requestId,
    required _OfflineNearbyOutgoingFile desc,
  }) async {
    _markNearbyTransferCancelled(desc.transferId);
    _markNearbyTransferUiCancelled(
      desc.transferId,
      detail: AppCopy.text('uia9b0c64'),
    );
    _clearNearbyRecovery([desc.transferId]);
    session.markTransferCancelled(
      desc.transferId,
      actor: 'sender',
      reason: 'user_cancelled',
    );
    await _logNearbyCancellationOnce(
      transferId: desc.transferId,
      fileName: desc.file.name,
      fileSize: desc.file.size,
      userOrDeviceName: peer.displayName,
      isSender: true,
      filePath: desc.file.path,
    );
    _scheduleTransferCleanup(desc.transferId);
    unawaited(
      _cancelNearbyTransferResponse(
        peer: peer,
        session: session,
        requestId: requestId,
        transferId: desc.transferId,
        actor: 'sender',
        reason: 'user_cancelled',
      ),
    );
  }
}
