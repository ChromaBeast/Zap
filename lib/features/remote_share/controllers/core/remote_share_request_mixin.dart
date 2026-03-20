part of '../remote_share_controller.dart';

mixin _RemoteShareRequestMixin on _RemoteShareStateMixin {
  /// Attempts to open the incoming request dialog if any pending requests exist.
  /// Returns true if a dialog was triggered.
  bool promptIncomingRequestDialog() {
    final requests = _requestService.incomingRequests;
    if (requests.isEmpty) return false;

    // If we thought a dialog was active but it is no longer open, reset.
    if (_activeDialogRequestId != null && !(Get.isDialogOpen ?? false)) {
      _activeDialogRequestId = null;
    }

    for (final req in requests) {
      final id = req.id;
      if (!req.isPending) continue;
      if (_shownRequestIds.contains(id)) continue;
      if (_showRequestDialog(req)) return true;
    }

    return _activeDialogRequestId != null;
  }

  void _initIncomingRequestListener() {
    if (Get.isRegistered<FriendShareController>()) return;
    _incomingRequestsWorker?.dispose();
    _incomingRequestsWorker =
        ever(_requestService.incomingRequests, (List<TransferRequest> requests) {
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
      if (requests.isEmpty) return;
      for (final req in requests) {
        final id = req.id;
        if (!req.isPending) continue;
        if (_shownRequestIds.contains(id)) continue;
        if (_requestActionsInFlight.contains(id)) continue;
        if (_showRequestDialog(req)) break;
      }
    });
  }

  /// Shows the incoming request dialog. Returns true if shown, false if another
  /// dialog is already open (request stays in queue and will retry).
  bool _showRequestDialog(TransferRequest request) {
    if (Get.isDialogOpen ?? false) return false;
    _shownRequestIds.add(request.id);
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
    final senderName = request.senderName ?? 'Someone';

    Get.dialog(
      TransferAcceptDialog(
        titleText: 'Receive File?',
        senderLabel: '$senderName wants to send you:',
        summaryName: summaryName,
        sizeLabel: '$sizeMb MB',
        previewNames: previewNames,
        remainingCount: fileCount > previewNames.length
            ? fileCount - previewNames.length
            : null,
        onReject: () {
          if (!_requestActionsInFlight.add(request.id)) return;
          Get.closeAllSnackbars();
          _activeDialogRequestId = null;
          _telemetry.event(request.id, 'incoming_request_rejected');
          _requestService.rejectRequest(request.id).whenComplete(() {
            _requestActionsInFlight.remove(request.id);
            promptIncomingRequestDialog();
          });
        },
        onAccept: () {
          Get.closeAllSnackbars();
          _activeDialogRequestId = null;
          _telemetry.event(request.id, 'incoming_request_accepted');
          _acceptRequest(request).whenComplete(() {
            _requestActionsInFlight.remove(request.id);
            promptIncomingRequestDialog();
          });
        },
      ),
      barrierDismissible: false,
    );
    return true;
  }

  Future<void> _acceptRequest(TransferRequest request) async {
    if (!_requestActionsInFlight.add(request.id)) {
      return;
    }

    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error('Device not ready',
          detail: 'Please try again in a moment.');
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final files = request.files;
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }
    _telemetry.event(request.id, 'incoming_request_accept_started', data: {
      'deviceId': deviceId,
      'fileCount': files.isNotEmpty ? files.length : 1,
    });

    try {
      await _requestService.acceptRequest(request.id, deviceId);
    } on FirebaseFunctionsException catch (e) {
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info('Request already handled',
            detail: 'Another device accepted or rejected it.');
        _requestActionsInFlight.remove(request.id);
        return;
      }
      AppToast.error('Accept failed', detail: e.message ?? e.code);
      Get.log('acceptRequest failed: ${e.code} ${e.message}');
      _requestActionsInFlight.remove(request.id);
      return;
    } catch (e) {
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('acceptRequest failed: $e');
      _requestActionsInFlight.remove(request.id);
      return;
    }

    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i++) {
        final file = files[i];
        final transferId = file.senderTransferId ??
            '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _currentTransferId ??= transferId;
        _addTransfer(ActiveTransfer(
          id: transferId,
          fileName: file.fileName,
          status: 'Waiting for sender...',
          progress: 0.0,
          isDownload: true,
        ));
        if (Get.isRegistered<NotificationService>()) {
          Get.find<NotificationService>().showTransferStartedNotification(
            transferId: transferId,
            fileName: file.fileName,
            isDownload: true,
          );
        }
      }
    } else {
      final transferId = request.senderTransferId ??
          DateTime.now().millisecondsSinceEpoch.toString();
      _currentTransferId = transferId;
      _addTransfer(ActiveTransfer(
        id: transferId,
        fileName: request.fileName ?? '',
        status: 'Waiting for sender...',
        progress: 0.0,
        isDownload: true,
      ));
      if (Get.isRegistered<NotificationService>()) {
        Get.find<NotificationService>().showTransferStartedNotification(
          transferId: transferId,
          fileName: request.fileName ?? '',
          isDownload: true,
        );
      }
    }
    AppToast.info('Waiting for connection...', detail: 'Transfer accepted');
    _requestActionsInFlight.remove(request.id);
  }
}
