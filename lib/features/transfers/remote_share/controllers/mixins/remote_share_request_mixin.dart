part of '../remote_share_workflow.dart';

/// Requests shown at once; nobody answers more than these at a time, and
/// senders could otherwise fill the list.
const int _maxPendingRequestCards = 10;

mixin _RemoteShareRequestMixin on _RemoteShareStateMixin {
  void _clearPendingRequestCards() {
    _activeRemoteTransfers
        .removeWhere((t) => t.id.startsWith('remote_request:'));
  }

  String _requestSummaryName(TransferRequest request) {
    final files = request.files;
    if (files.length > 1) {
      final folderName = _commonFolderPrefix(files);
      if (folderName != null) return '${files.length} files from $folderName/';
      return '${files.length} files';
    }
    if (files.isNotEmpty) return files.first.fileName;
    return request.fileName ?? 'Incoming file';
  }

  static String? _commonFolderPrefix(List<TransferRequestFile> files) {
    final topDirs = <String>{};
    for (final file in files) {
      final folders = TransferStringUtils.safeFolderSegments(file.relativePath);
      if (folders.isEmpty) return null;
      topDirs.add(folders.first);
    }
    if (topDirs.length == 1) return topDirs.first;
    return null;
  }

  String _requestDetail(TransferRequest request) {
    final sender = sanitizeSenderLabel(request.senderName,
        senderId: request.senderId, fallback: AppCopy.text('uiSomeone'));
    final totalSize = request.totalSize ?? request.fileSize ?? 0;
    return '$sender wants to send ${FileSizeFormatter.format(totalSize)}';
  }

  void _syncPendingRequestCards(List<TransferRequest> requests) {
    if (Zap.find<FriendShareRuntimeService>().isControllerAvailable) {
      _clearPendingRequestCards();
      return;
    }
    final pendingIds = <String>{};
    for (final req in requests) {
      if (!req.isPending || _requestActionsInFlight.contains(req.id)) continue;
      // Oldest first. Answering one changes [requests], which runs this again
      // and brings in the next.
      if (pendingIds.length >= _maxPendingRequestCards) break;
      pendingIds.add(_requestTransferId(req.id));
      _upsertPendingRequestCard(req);
    }
    _activeRemoteTransfers.removeWhere((t) {
      if (!t.id.startsWith('remote_request:')) return false;
      final reqId = t.id.substring('remote_request:'.length);
      if (_requestActionsInFlight.contains(reqId)) return false;
      return !pendingIds.contains(t.id);
    });
  }

  void _upsertPendingRequestCard(TransferRequest req) {
    final transferId = _requestTransferId(req.id);
    final senderLabel =
        sanitizeSenderLabel(req.senderName, senderId: req.senderId);
    final batchCount = req.files.isNotEmpty ? req.files.length : 1;
    final idx = _activeRemoteTransfers.indexWhere((t) => t.id == transferId);
    final transfer = ActiveTransfer(
      id: transferId,
      fileName: _requestSummaryName(req),
      status: AppCopy.text('uiWaitingForYourDecision'),
      progress: 0.0,
      isDownload: true,
      detail: _requestDetail(req),
      targetLabel: senderLabel,
      batchIndex: 1,
      batchCount: batchCount,
      phase: TransferUiPhase.waiting,
    );
    if (idx == -1) {
      _addTransfer(transfer);
    } else {
      _activeRemoteTransfers[idx] = _activeRemoteTransfers[idx].copyWith(
        fileName: transfer.fileName,
        status: transfer.status,
        detail: transfer.detail,
        targetLabel: senderLabel,
        batchIndex: 1,
        batchCount: batchCount,
        phase: TransferUiPhase.waiting,
      );
    }
    _setTransferActions(
      transferId,
      primaryLabel: AppCopy.text('ui50b26149'),
      primaryAction: () {
        _updateTransfer(
          transferId,
          status: 'Connecting to sender…',
          detail: _requestDetail(req),
          targetLabel: senderLabel,
          batchIndex: 1,
          batchCount: batchCount,
          phase: TransferUiPhase.preparing,
        );
        _setTransferActions(transferId);
        _acceptRequest(req);
      },
      secondaryLabel: AppCopy.text('ui58eaef39'),
      secondaryAction: () => _declineRequestCard(
        req,
        transferId: transferId,
        senderLabel: senderLabel,
        batchCount: batchCount,
      ),
    );
  }

  void _declineRequestCard(
    TransferRequest req, {
    required String transferId,
    required String? senderLabel,
    required int batchCount,
  }) {
    if (!_requestActionsInFlight.add(req.id)) return;
    _updateTransfer(
      transferId,
      status: 'Declining…',
      detail: _requestDetail(req),
      targetLabel: senderLabel,
      batchIndex: 1,
      batchCount: batchCount,
      phase: TransferUiPhase.cancelled,
    );
    _setTransferActions(transferId);
    _telemetry.event(req.id, 'incoming_request_rejected');
    _requestService.rejectRequest(req.id).catchError((Object error) {
      Zap.log('RemoteShareRequestMixin: Failed to reject request: $error');
    }).whenComplete(() {
      _requestActionsInFlight.remove(req.id);
      _activeRemoteTransfers.removeWhere((t) => t.id == transferId);
    });
  }

  /// Attempts to open the incoming request dialog if any pending requests exist.
  /// Returns true if a dialog was triggered.
  bool promptIncomingRequestDialog() {
    if (Zap.find<FriendShareRuntimeService>().isControllerAvailable) {
      _clearPendingRequestCards();
      return false;
    }
    final requests = _requestService.incomingRequests;
    _syncPendingRequestCards(requests);
    return requests.any((req) => req.isPending);
  }

  void _initIncomingRequestListener() {
    if (Zap.find<FriendShareRuntimeService>().isControllerAvailable) return;
    _incomingRequestsAppSubscription?.dispose();
    _incomingRequestsAppSubscription = listenSignal(
        _requestService.incomingRequests, (List<TransferRequest> requests) {
      _syncPendingRequestCards(requests);
    });
  }
}
