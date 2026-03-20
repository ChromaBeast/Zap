part of '../friend_share_controller.dart';

extension FriendShareReceiverLogic on FriendShareController {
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
    final requestId = request.id;
    if (!_tryAcquireTransferAdmission(
      context: 'friend_receive:$requestId',
      kind: WebRTCTransferAdmissionKind.receive,
      transferId: requestId,
    )) {
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final files = request.files;
    // Pre-authorize so WebRTC skips its own accept dialog.
    if (files.isNotEmpty) {
      _webRTCManager.setAutoAcceptForCount(files.length);
    } else {
      _webRTCManager.setAutoAcceptNext();
    }

    try {
      _telemetry.event(request.id, 'accepting');
      await _requestService.acceptRequest(request.id, deviceId);
    } on FirebaseFunctionsException catch (e) {
      _releaseTransferAdmissionFor(
        requestId,
        reason: 'friend_receive_accept_failed',
      );
      if (e.code == 'failed-precondition' ||
          e.code == 'not-found' ||
          e.code == 'permission-denied') {
        AppToast.info('Request already handled',
            detail: 'Another device accepted or rejected it.');
        _requestActionsInFlight.remove(request.id);
        return;
      }
      AppToast.error('Accept failed', detail: e.message ?? e.code);
      Get.log('FriendShare: acceptRequest failed: ${e.code} ${e.message}');
      _requestActionsInFlight.remove(request.id);
      return;
    } catch (e) {
      _releaseTransferAdmissionFor(
        requestId,
        reason: 'friend_receive_accept_failed',
      );
      AppToast.error('Accept failed', detail: e.toString());
      Get.log('FriendShare: acceptRequest failed: $e');
      _requestActionsInFlight.remove(request.id);
      return;
    }

    final senderUid = request.senderId;
    if (senderUid != null) {
      _autoAcceptSenders[senderUid] = DateTime.now();
    }

    if (files.isNotEmpty) {
      for (var i = 0; i < files.length; i += 1) {
        final file = files[i];
        final localId = file.senderTransferId ??
            '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
        _addTransfer(localId, file.fileName, isDownload: true);
        _update(localId, status: 'Waiting for sender...');
        _telemetry.start(localId, type: 'friend_receive', context: {
          'senderUid': senderUid,
          'fileName': file.fileName,
          'fileSize': file.fileSize,
          'batchIndex': i + 1,
          'batchCount': files.length,
        });

        if (senderUid != null && file.senderTransferId != null) {
          _progressService.watchProgress(
            senderUid: senderUid,
            transferId: file.senderTransferId!,
            onProgress: (p) => _update(localId, progress: p),
            onStatus: (s) {
              if (s == 'done') {
                _update(localId, status: 'Completed', progress: 1.0);
                if (Get.isRegistered<NotificationService>()) {
                  Get.find<NotificationService>().completeTransferNotification(
                    transferId: file.senderTransferId!,
                    fileName: file.fileName,
                    isDownload: true,
                  );
                }
                _progressService.cancelWatch(file.senderTransferId!);
                _scheduleCleanup(localId);
                _telemetry.end(localId, 'completed');
                _releaseTransferAdmissionFor(
                  requestId,
                  reason: 'friend_receive_done',
                );
              } else if (s == 'cancelled') {
                _update(localId, status: 'Cancelled');
                if (Get.isRegistered<NotificationService>()) {
                  Get.find<NotificationService>()
                      .cancelTransferNotification(file.senderTransferId!);
                }
                _progressService.cancelWatch(file.senderTransferId!);
                _scheduleCleanup(localId);
                _telemetry.end(localId, 'cancelled');
                _releaseTransferAdmissionFor(
                  requestId,
                  reason: 'friend_receive_cancelled',
                );
              } else {
                _update(localId, status: 'Receiving...');
              }
            },
          );
        } else {
          _update(localId, status: 'Failed: missing sender info');
          _scheduleCleanup(localId);
          _telemetry
              .end(localId, 'failed', data: {'reason': 'missing sender info'});
          _releaseTransferAdmissionFor(
            requestId,
            reason: 'friend_receive_missing_sender',
          );
        }
      }
    } else {
      final senderTransferId = request.senderTransferId;
      final transferId =
          senderTransferId ?? '${DateTime.now().millisecondsSinceEpoch}_recv';
      _addTransfer(transferId, request.fileName ?? '', isDownload: true);
      _update(transferId, status: 'Waiting for sender...');
      _telemetry.start(transferId, type: 'friend_receive', context: {
        'senderUid': request.senderId,
        'fileName': request.fileName,
        'fileSize': request.fileSize,
      });

      if (senderUid != null && senderTransferId != null) {
        _progressService.watchProgress(
          senderUid: senderUid,
          transferId: senderTransferId,
          onProgress: (p) => _update(transferId, progress: p),
          onStatus: (s) {
            if (s == 'done') {
              _update(transferId, status: 'Completed', progress: 1.0);
              if (Get.isRegistered<NotificationService>()) {
                Get.find<NotificationService>().completeTransferNotification(
                  transferId: senderTransferId,
                  fileName: request.fileName ?? '',
                  isDownload: true,
                );
              }
              _progressService.cancelWatch(senderTransferId);
              _scheduleCleanup(transferId);
              _telemetry.end(transferId, 'completed');
              _releaseTransferAdmissionFor(
                requestId,
                reason: 'friend_receive_done',
              );
            } else if (s == 'cancelled') {
              _update(transferId, status: 'Cancelled');
              if (Get.isRegistered<NotificationService>()) {
                Get.find<NotificationService>()
                    .cancelTransferNotification(senderTransferId);
              }
              _progressService.cancelWatch(senderTransferId);
              _scheduleCleanup(transferId);
              _telemetry.end(transferId, 'cancelled');
              _releaseTransferAdmissionFor(
                requestId,
                reason: 'friend_receive_cancelled',
              );
            } else {
              _update(transferId, status: 'Receiving...');
            }
          },
        );
      } else {
        _update(transferId, status: 'Failed: missing sender info');
        _scheduleCleanup(transferId);
        _telemetry
            .end(transferId, 'failed', data: {'reason': 'missing sender info'});
        _releaseTransferAdmissionFor(
          requestId,
          reason: 'friend_receive_missing_sender',
        );
      }
    }

    AppToast.info('Waiting for connection...', detail: 'Transfer accepted');
    _requestActionsInFlight.remove(request.id);
  }
}
