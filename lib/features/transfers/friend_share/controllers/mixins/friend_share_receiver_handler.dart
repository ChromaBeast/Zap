part of '../friend_share_workflow.dart';

extension FriendShareReceiverHandler on FriendShareWorkflow {
  String _requestTransferId(String requestId) => 'friend_request:$requestId';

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

  /// The sender picks their own display name, so it is cleaned and carries a
  /// short id, as in the accept dialog.
  String _requestSenderLabel(TransferRequest request) => sanitizeSenderLabel(
        request.senderName,
        senderId: request.senderId,
        fallback: AppCopy.text('uiSomeone'),
      );

  String _requestDetail(TransferRequest request) {
    final sender = _requestSenderLabel(request);
    final totalSize = request.totalSize ?? request.fileSize ?? 0;
    return '$sender wants to send ${FileSizeFormatter.format(totalSize)}';
  }

  void _syncPendingRequestCards(List<TransferRequest> requests) {
    final pendingIds = <String>{};
    for (final req in requests) {
      if (!req.isPending ||
          _handledRequestIds.contains(req.id) ||
          _requestActionsInFlight.contains(req.id)) {
        continue;
      }
      pendingIds.add(_requestTransferId(req.id));
      _upsertPendingRequestCard(req);
    }
    _removeStalePendingRequestCards(pendingIds);
  }

  void _upsertPendingRequestCard(TransferRequest req) {
    final transferId = _requestTransferId(req.id);
    final senderLabel = _requestSenderLabel(req);
    final batchCount = req.files.isNotEmpty ? req.files.length : 1;
    _transfers[transferId] = (_transfers[transferId] ??
            ActiveTransfer(
              id: transferId,
              fileName: _requestSummaryName(req),
              status: AppCopy.text('uiWaitingForYourDecision'),
              progress: 0.0,
              isDownload: true,
              targetLabel: senderLabel,
              batchIndex: 1,
              batchCount: batchCount,
              phase: TransferUiPhase.waiting,
            ))
        .copyWith(
      fileName: _requestSummaryName(req),
      status: AppCopy.text('uiWaitingForYourDecision'),
      detail: _requestDetail(req),
      targetLabel: senderLabel,
      batchIndex: 1,
      batchCount: batchCount,
      phase: TransferUiPhase.waiting,
    );
    _setActions(
      transferId,
      primaryLabel: AppCopy.text('ui50b26149'),
      primaryAction: () {
        _update(
          transferId,
          status: 'Connecting to sender…',
          detail: _requestDetail(req),
          targetLabel: senderLabel,
          batchIndex: 1,
          batchCount: batchCount,
          phase: TransferUiPhase.preparing,
        );
        _setActions(transferId);
        unawaited(_promptRequestAcceptance(req));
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
    _handledRequestIds.add(req.id);
    _update(transferId,
        status: 'Declining…',
        detail: _requestDetail(req),
        targetLabel: senderLabel,
        batchIndex: 1,
        batchCount: batchCount,
        phase: TransferUiPhase.cancelled);
    _setActions(transferId);
    _requestService.rejectRequest(req.id).catchError((Object error) {
      Zap.log('FriendShareReceiverHandler: Failed to reject request: $error');
    }).whenComplete(() {
      _requestActionsInFlight.remove(req.id);
      _transfers.remove(transferId);
    });
  }

  void _removeStalePendingRequestCards(Set<String> pendingIds) {
    final staleIds = _transfers.keys.where((id) {
      if (!id.startsWith('friend_request:')) return false;
      final reqId = id.substring('friend_request:'.length);
      if (_handledRequestIds.contains(reqId) ||
          _requestActionsInFlight.contains(reqId)) {
        return false;
      }
      return !pendingIds.contains(id);
    }).toList(growable: false);
    for (final staleId in staleIds) {
      _transfers.remove(staleId);
    }
  }

  void _watchIncomingRequests() {
    _incomingRequestsSub?.cancel();
    _incomingRequestsSub = _requestService.incomingRequests.listen(
      _handleRequests,
    );
  }

  /// Called when the app is foregrounded after a notification tap.
  void recheckPendingRequests() {
    _handleRequests(_requestService.incomingRequests);
  }

  void _handleRequests(List<TransferRequest> requests) {
    _syncPendingRequestCards(requests);
  }
}
