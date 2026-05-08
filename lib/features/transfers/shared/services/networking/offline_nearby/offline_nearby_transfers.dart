part of 'offline_nearby_service.dart';

final Expando<Map<String, DateTime>> _offlineNearbyTransferStartedAt =
    Expando<Map<String, DateTime>>();

Map<String, DateTime> _offlineNearbyTransferStartTimesFor(
  OfflineNearbyService service,
) {
  return _offlineNearbyTransferStartedAt[service] ??= <String, DateTime>{};
}

Duration? _offlineNearbyEtaFor(
  OfflineNearbyService service,
  String transferId,
  double progress,
) {
  if (progress <= 0 || progress >= 1) {
    return progress >= 1 ? Duration.zero : null;
  }
  final startedAt = _offlineNearbyTransferStartTimesFor(service)[transferId];
  if (startedAt == null) return null;
  final elapsed = DateTime.now().difference(startedAt);
  if (elapsed.inMilliseconds <= 0) return null;
  final remainingMillis =
      (elapsed.inMilliseconds * ((1 / progress) - 1)).round();
  if (remainingMillis <= 0) return null;
  return Duration(milliseconds: remainingMillis);
}

extension OfflineNearbyTransfers on OfflineNearbyService {
  bool _isNearbyTransferCancelled(String transferId) {
    return _cancelledNearbyTransferIds.contains(transferId);
  }

  bool _markNearbyTransferCancelled(String transferId) {
    return _cancelledNearbyTransferIds.add(transferId);
  }

  void _forgetNearbyTransferState(String transferId) {
    _cancelledNearbyTransferIds.remove(transferId);
    _loggedNearbyCancellationIds.remove(transferId);
  }

  void _addTransfer(ActiveTransfer transfer) {
    final startedAt = _offlineNearbyTransferStartTimesFor(this);
    while (activeTransfers.length >= OfflineNearbyService._maxTransfers) {
      final oldest = activeTransfers.first;
      _transferCleanupTimers.remove(oldest.id)?.cancel();
      startedAt.remove(oldest.id);
      _forgetNearbyTransferState(oldest.id);
      activeTransfers.removeAt(0);
    }
    startedAt.putIfAbsent(transfer.id, DateTime.now);
    activeTransfers.removeWhere((item) => item.id == transfer.id);
    activeTransfers.add(transfer);
  }

  void _updateTransfer(
    String transferId, {
    String? status,
    double? progress,
    String? detail,
    String? targetLabel,
    int? batchIndex,
    int? batchCount,
    Duration? etaRemaining,
    TransferUiPhase? phase,
  }) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    if (progress != null) {
      _offlineNearbyTransferStartTimesFor(this)
          .putIfAbsent(transferId, DateTime.now);
    }
    final current = activeTransfers[index];
    activeTransfers[index] = current.copyWith(
      status: status,
      progress: progress,
      detail: detail,
      targetLabel: targetLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      etaRemaining: etaRemaining ??
          (progress == null
              ? null
              : _offlineNearbyEtaFor(this, transferId, progress)),
      phase: phase,
    );
  }

  void _setTransferActions(
    String transferId, {
    String? primaryLabel,
    VoidCallback? primaryAction,
    String? secondaryLabel,
    VoidCallback? secondaryAction,
  }) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    final current = activeTransfers[index];
    if (primaryLabel == null || primaryAction == null) {
      activeTransfers[index] = current.copyWith(clearActions: true);
      return;
    }
    activeTransfers[index] = current.copyWith(
      actionLabel: primaryLabel,
      action: primaryAction,
      secondaryActionLabel: secondaryLabel,
      secondaryAction: secondaryAction,
    );
  }

  void _scheduleTransferCleanup(String transferId) {
    _transferCleanupTimers.remove(transferId)?.cancel();
    _transferCleanupTimers[transferId] = Timer(
      const Duration(seconds: 30),
      () {
        activeTransfers.removeWhere((item) => item.id == transferId);
        _transferCleanupTimers.remove(transferId);
        _offlineNearbyTransferStartTimesFor(this).remove(transferId);
        _forgetNearbyTransferState(transferId);
      },
    );
  }

  void _dismissTransfer(String transferId) {
    _transferCleanupTimers.remove(transferId)?.cancel();
    _offlineNearbyTransferStartTimesFor(this).remove(transferId);
    _forgetNearbyTransferState(transferId);
    activeTransfers.removeWhere((item) => item.id == transferId);
  }

  void _clearNearbyTransferActions(String transferId) {
    final index = activeTransfers.indexWhere((item) => item.id == transferId);
    if (index == -1) return;
    activeTransfers[index] =
        activeTransfers[index].copyWith(clearActions: true);
  }

  Future<void> _logNearbyCancellationOnce({
    required String transferId,
    required String fileName,
    required int fileSize,
    required String userOrDeviceName,
    required bool isSender,
    String? filePath,
  }) async {
    if (!_loggedNearbyCancellationIds.add(transferId)) return;
    await _logHistory(
      historyId: transferId,
      transferId: transferId,
      fileName: fileName,
      fileSize: fileSize,
      userOrDeviceName: userOrDeviceName,
      isSender: isSender,
      status: 'cancelled',
      filePath: filePath,
    );
  }

  void _markNearbyTransferUiCancelled(
    String transferId, {
    String? detail,
  }) {
    _updateTransfer(
      transferId,
      status: 'Cancelled',
      detail: detail ?? 'Transfer cancelled',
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
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.headers.set('x-zap-auth', _sessionToken(session));
      request.write(jsonEncode({
        'requestId': requestId,
        'transferId': transferId,
        'actor': actor,
        'reason': reason,
      }));
      await request.close();
    } catch (e) {
      AppResources.log(
        'OfflineNearby: cancel request failed for '
        '${TransferDiagnosticsPolicy.publicId(transferId)}: $e',
      );
    } finally {
      client.close(force: true);
    }
  }

  Future<bool> _confirmNearbyCancellation(String fileName) async {
    final result = await AppResources.dialog<bool>(
      AppConfirmDialog(
        titleText: 'Cancel Transfer?',
        content: Text(
          'Stop $fileName now? Partial data will be removed and the transfer will not resume.',
        ),
        primaryLabel: 'Cancel Transfer',
        onPrimary: () => AppResources.back(result: true),
        secondaryLabel: 'Keep Going',
        onSecondary: () => AppResources.back(result: false),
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
    if (AppResources.isDialogOpen ?? false) {
      AppResources.back();
    }
    _markNearbyTransferCancelled(file.transferId);
    _markNearbyTransferUiCancelled(
      file.transferId,
      detail: 'Cancelled by you.',
    );
    final resolution = await _resolveReceiveResolution(accepted, file);
    final tempFile = File(resolution.tempPath);
    if (await tempFile.exists()) {
      await tempFile.delete();
    }
    AppResources.find<ReceivePreferencesService>().completeTransfer(file.transferId);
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
    if (AppResources.isDialogOpen ?? false) {
      AppResources.back();
    }
    _markNearbyTransferCancelled(desc.transferId);
    _markNearbyTransferUiCancelled(
      desc.transferId,
      detail: 'Cancelled by you.',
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
