part of '../remote_share_controller.dart';

mixin _RemoteShareRequestMixin on _RemoteShareStateMixin {
  String _requestTransferId(String requestId) => 'remote_request:$requestId';

  void _clearPendingRequestCards() {
    _activeRemoteTransfers
        .removeWhere((t) => t.id.startsWith('remote_request:'));
  }

  String _requestSummaryName(TransferRequest request) {
    final files = request.files;
    if (files.length > 1) return '${files.length} files';
    if (files.isNotEmpty) return files.first.fileName;
    return request.fileName ?? 'Incoming file';
  }

  String _requestDetail(TransferRequest request) {
    final sender = request.senderName ?? 'Someone';
    final totalSize = request.totalSize ?? request.fileSize ?? 0;
    final sizeMb = (totalSize / (1024 * 1024)).toStringAsFixed(1);
    return '$sender wants to send $sizeMb MB';
  }

  void _syncPendingRequestCards(List<TransferRequest> requests) {
    if (Get.find<FriendShareRuntimeService>().isControllerAvailable) {
      _clearPendingRequestCards();
      return;
    }
    final pendingIds = <String>{};
    for (final req in requests) {
      if (!req.isPending || _requestActionsInFlight.contains(req.id)) continue;
      final transferId = _requestTransferId(req.id);
      pendingIds.add(transferId);
      final idx = _activeRemoteTransfers.indexWhere((t) => t.id == transferId);
      final transfer = ActiveTransfer(
        id: transferId,
        fileName: _requestSummaryName(req),
        status: 'Waiting for your decision',
        progress: 0.0,
        isDownload: true,
        detail: _requestDetail(req),
      );
      if (idx == -1) {
        _addTransfer(transfer);
      } else {
        _activeRemoteTransfers[idx] = _activeRemoteTransfers[idx].copyWith(
          fileName: transfer.fileName,
          status: transfer.status,
          detail: transfer.detail,
        );
      }
      _setTransferActions(
        transferId,
        primaryLabel: 'Accept',
        primaryAction: () {
          _updateTransfer(
            transferId,
            status: 'Accepting...',
            detail: _requestDetail(req),
          );
          _setTransferActions(transferId);
          _acceptRequest(req);
        },
        secondaryLabel: 'Decline',
        secondaryAction: () {
          if (!_requestActionsInFlight.add(req.id)) return;
          _updateTransfer(
            transferId,
            status: 'Declining...',
            detail: _requestDetail(req),
          );
          _setTransferActions(transferId);
          _telemetry.event(req.id, 'incoming_request_rejected');
          _requestService.rejectRequest(req.id).whenComplete(() {
            _requestActionsInFlight.remove(req.id);
            _activeRemoteTransfers.removeWhere((t) => t.id == transferId);
          });
        },
      );
    }
    _activeRemoteTransfers.removeWhere((t) =>
        t.id.startsWith('remote_request:') && !pendingIds.contains(t.id));
  }

  /// Attempts to open the incoming request dialog if any pending requests exist.
  /// Returns true if a dialog was triggered.
  bool promptIncomingRequestDialog() {
    if (Get.find<FriendShareRuntimeService>().isControllerAvailable) {
      _clearPendingRequestCards();
      return false;
    }
    final requests = _requestService.incomingRequests;
    _syncPendingRequestCards(requests);
    return requests.any((req) => req.isPending);
  }

  void _initIncomingRequestListener() {
    if (Get.find<FriendShareRuntimeService>().isControllerAvailable) return;
    _incomingRequestsWorker?.dispose();
    _incomingRequestsWorker = ever(_requestService.incomingRequests,
        (List<TransferRequest> requests) {
      _syncPendingRequestCards(requests);
    });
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
