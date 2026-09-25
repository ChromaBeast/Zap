part of '../remote_share_workflow.dart';

extension _RemoteShareRequestAccept on _RemoteShareStateMixin {
  Future<void> _acceptRequest(TransferRequest request) async {
    if (!_requestActionsInFlight.add(request.id)) return;

    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error(
        'Device not ready',
        detail: 'Please try again in a moment.',
      );
      _activeRemoteTransfers
          .removeWhere((t) => t.id == _requestTransferId(request.id));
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
    } on ZapCallableException catch (e) {
      _activeRemoteTransfers
          .removeWhere((t) => t.id == _requestTransferId(request.id));
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info(
          'Request already handled',
          detail: 'Another device accepted or rejected it.',
        );
        _requestActionsInFlight.remove(request.id);
        return;
      }
      AppToast.error('Accept failed', detail: e.message);
      Zap.log('acceptRequest failed: ${e.code} ${e.message}');
      _requestActionsInFlight.remove(request.id);
      return;
    } catch (e) {
      _activeRemoteTransfers
          .removeWhere((t) => t.id == _requestTransferId(request.id));
      AppToast.error('Accept failed', detail: e.toString());
      Zap.log('acceptRequest failed: $e');
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final senderLabel = request.senderName ?? request.senderId;
    _activeRemoteTransfers
        .removeWhere((t) => t.id == _requestTransferId(request.id));

    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i += 1) {
        final file = files[i];
        final transferId = file.senderTransferId ??
            '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _currentTransferId ??= transferId;
        _addTransfer(ActiveTransfer(
          id: transferId,
          fileName: file.fileName,
          status: 'Waiting for sender…',
          progress: 0.0,
          isDownload: true,
          targetLabel: senderLabel,
          batchIndex: i + 1,
          batchCount: files.length,
          phase: TransferUiPhase.waiting,
        ));
        if (Zap.isRegistered<NotificationService>()) {
          Zap.find<NotificationService>().showTransferStartedNotification(
            transferId: transferId,
            fileName: file.fileName,
            isDownload: true,
            status: 'Waiting for sender…',
            detail: 'Accepted on this device.',
            stage: TransferNotificationStage.waiting,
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
        status: 'Waiting for sender…',
        progress: 0.0,
        isDownload: true,
        targetLabel: senderLabel,
        batchIndex: 1,
        batchCount: 1,
        phase: TransferUiPhase.waiting,
      ));
      if (Zap.isRegistered<NotificationService>()) {
        Zap.find<NotificationService>().showTransferStartedNotification(
          transferId: transferId,
          fileName: request.fileName ?? '',
          isDownload: true,
          status: 'Waiting for sender…',
          detail: 'Accepted on this device.',
          stage: TransferNotificationStage.waiting,
        );
      }
    }

    AppToast.info('Waiting for connection…', detail: 'Transfer accepted');
    _requestActionsInFlight.remove(request.id);
  }
}
