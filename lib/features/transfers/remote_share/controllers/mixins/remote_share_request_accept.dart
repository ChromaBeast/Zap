part of '../remote_share_workflow.dart';

extension _RemoteShareRequestAccept on _RemoteShareStateMixin {
  Future<void> _acceptRequest(TransferRequest request) async {
    if (!_requestActionsInFlight.add(request.id)) return;

    final deviceId = _deviceService.currentDeviceId;
    if (deviceId == null) {
      AppToast.error(
        AppCopy.text('uifc966021'),
        detail: AppCopy.text('uiae9f3da4'),
      );
      _activeRemoteTransfers
          .removeWhere((t) => t.id == _requestTransferId(request.id));
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final files = request.files;
    _webRTCManager.approveIncomingFiles(
      approvedIncomingFiles(request),
      senderUid: request.senderId,
    );
    _telemetry.event(request.id, 'incoming_request_accept_started', data: {
      'deviceId': deviceId,
      'fileCount': files.isNotEmpty ? files.length : 1,
    });

    if (!await _sendRequestAcceptance(request, deviceId)) {
      _webRTCManager.revokeIncomingFiles(
        approvedIncomingFiles(request),
        senderUid: request.senderId,
      );
      return;
    }

    final senderLabel =
        sanitizeSenderLabel(request.senderName, senderId: request.senderId);
    _activeRemoteTransfers
        .removeWhere((t) => t.id == _requestTransferId(request.id));

    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i += 1) {
        final file = files[i];
        final transferId = file.senderTransferId ??
            '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _currentTransferId ??= transferId;
        _trackWaitingForSender(
          transferId: transferId,
          fileName: file.fileName,
          senderLabel: senderLabel,
          batchIndex: i + 1,
          batchCount: files.length,
        );
      }
    } else {
      final transferId = request.senderTransferId ??
          DateTime.now().millisecondsSinceEpoch.toString();
      _currentTransferId = transferId;
      _trackWaitingForSender(
        transferId: transferId,
        fileName: request.fileName ?? '',
        senderLabel: senderLabel,
        batchIndex: 1,
        batchCount: 1,
      );
    }

    AppToast.info(AppCopy.text('uid365c52f'),
        detail: AppCopy.text('ui92243173'));
    _requestActionsInFlight.remove(request.id);
  }

  /// False when the request could not be accepted; the failure is reported and
  /// the in-flight guard released.
  Future<bool> _sendRequestAcceptance(
    TransferRequest request,
    String deviceId,
  ) async {
    try {
      await _requestService.acceptRequest(request.id, deviceId);
      return true;
    } on ZapCallableException catch (e) {
      _activeRemoteTransfers
          .removeWhere((t) => t.id == _requestTransferId(request.id));
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info(
          AppCopy.text('ui6c1f346c'),
          detail: AppCopy.text('ui4896335f'),
        );
        _requestActionsInFlight.remove(request.id);
        return false;
      }
      AppToast.error(AppCopy.text('ui14d643a6'), detail: e.message);
      Zap.log('acceptRequest failed: ${e.code} ${e.message}');
      _requestActionsInFlight.remove(request.id);
      return false;
    } catch (e) {
      _activeRemoteTransfers
          .removeWhere((t) => t.id == _requestTransferId(request.id));
      AppToast.error(AppCopy.text('ui14d643a6'),
          detail: ErrorFeedbackMapper.toastDetail(e));
      Zap.log('acceptRequest failed: $e');
      _requestActionsInFlight.remove(request.id);
      return false;
    }
  }

  void _trackWaitingForSender({
    required String transferId,
    required String fileName,
    required String? senderLabel,
    required int batchIndex,
    required int batchCount,
  }) {
    _addTransfer(ActiveTransfer(
      id: transferId,
      fileName: fileName,
      status: 'Waiting for sender…',
      progress: 0.0,
      isDownload: true,
      targetLabel: senderLabel,
      batchIndex: batchIndex,
      batchCount: batchCount,
      phase: TransferUiPhase.waiting,
    ));
    if (Zap.isRegistered<NotificationService>()) {
      Zap.find<NotificationService>().showTransferStartedNotification(
        transferId: transferId,
        fileName: fileName,
        isDownload: true,
        status: 'Waiting for sender…',
        detail: AppCopy.text('ui8aca607b'),
        stage: TransferNotificationStage.waiting,
      );
    }
  }
}
