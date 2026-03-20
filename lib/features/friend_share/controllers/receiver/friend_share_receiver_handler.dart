part of '../friend_share_controller.dart';

extension FriendShareReceiverHandler on FriendShareController {
  void _watchIncomingRequests() {
    _incomingRequestsSub?.cancel();
    // Use listen() so we do not miss the first emission.
    _incomingRequestsSub = _requestService.incomingRequests.listen(
      _handleRequests,
    );
  }

  /// Called when the app is foregrounded after a notification tap.
  void recheckPendingRequests() {
    _handleRequests(_requestService.incomingRequests);
  }

  void _handleRequests(List<TransferRequest> requests) {
    // If we thought a dialog was active but it is no longer open, reset.
    if (_activeDialogRequestId != null && !(Get.isDialogOpen ?? false)) {
      _activeDialogRequestId = null;
    }

    // Auto-dismiss dialog if the active request is no longer pending.
    final activeId = _activeDialogRequestId;
    if (activeId != null) {
      final stillPending =
          requests.any((r) => r.id == activeId && r.isPending);
      if (!stillPending) {
        _activeDialogRequestId = null;
        Get.closeAllSnackbars();
        if (Get.isDialogOpen ?? false) Get.back();
      }
    }

    // Show dialog for the first pending request not already handled.
    if (_activeDialogRequestId != null) return;
    for (final req in requests) {
      final id = req.id;
      if (!req.isPending) continue;
      if (_handledRequestIds.contains(id)) continue;
      if (_requestActionsInFlight.contains(id)) continue;

      final senderUid = req.senderId;
      if (senderUid != null) {
        final lastAccepted = _autoAcceptSenders[senderUid];
        if (lastAccepted != null &&
            DateTime.now().difference(lastAccepted).inSeconds <=
                FriendShareController._autoAcceptWindowSeconds) {
          _handledRequestIds.add(id);
          _activeDialogRequestId = id;
          _acceptRequest(req);
          _activeDialogRequestId = null;
          break;
        }
      }

      _activeDialogRequestId = id;
      _showIncomingRequestDialog(req);
      break;
    }
  }

  void _showIncomingRequestDialog(TransferRequest request) {
    if (Get.isDialogOpen ?? false) return;
    _activeDialogRequestId = request.id;
    Get.closeAllSnackbars();

    final files = request.files;
    final fileCount = files.isNotEmpty ? files.length : 1;
    final totalSize = request.totalSize ?? request.fileSize ?? 0;
    final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(1);
    final summaryName = fileCount > 1
        ? '$fileCount files'
        : (files.isNotEmpty ? files.first.fileName : (request.fileName ?? ''));
    final previewNames = files.take(3).map((f) => f.fileName).toList();

    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Receive File?',
        senderLabel: '${request.senderName} wants to send you:',
        summaryName: summaryName,
        sizeLabel: '$sizeMb MB',
        previewNames: previewNames,
        remainingCount: fileCount > previewNames.length
            ? fileCount - previewNames.length
            : null,
        onReject: () {
          if (!_requestActionsInFlight.add(request.id)) return;
          Get.closeAllSnackbars();
          _handledRequestIds.add(request.id);
          _activeDialogRequestId = null;
          _requestService
              .rejectRequest(request.id)
              .whenComplete(() => _requestActionsInFlight.remove(request.id));
        },
        onAccept: () {
          Get.closeAllSnackbars();
          _handledRequestIds.add(request.id);
          _activeDialogRequestId = null;
          _acceptRequest(request)
              .whenComplete(() => _requestActionsInFlight.remove(request.id));
        },
      ),
      barrierDismissible: false,
    );
  }
}
