part of '../friend_share_controller.dart';

void _watchFriendShareAcceptedFiles(
  FriendShareController controller, {
  required String requestId,
  required String? senderUid,
  required List<TransferRequestFile> files,
}) {
  for (var i = 0; i < files.length; i += 1) {
    final file = files[i];
    final localId =
        file.senderTransferId ?? '${DateTime.now().millisecondsSinceEpoch}_recv_$i';
    controller._addTransfer(localId, file.fileName, isDownload: true);
    controller._update(localId, status: 'Waiting for sender...');
    controller._telemetry.start(localId, type: 'friend_receive', context: {
      'senderUid': senderUid,
      'fileName': file.fileName,
      'fileSize': file.fileSize,
      'batchIndex': i + 1,
      'batchCount': files.length,
    });

    if (senderUid != null && file.senderTransferId != null) {
      _watchFriendShareProgress(
        controller,
        requestId: requestId,
        senderUid: senderUid,
        localTransferId: localId,
        remoteTransferId: file.senderTransferId!,
        fileName: file.fileName,
      );
    } else {
      _markFriendShareMissingSender(
        controller,
        requestId: requestId,
        transferId: localId,
      );
    }
  }
}

void _watchFriendShareSingleFile(
  FriendShareController controller, {
  required TransferRequest request,
  required String requestId,
  required String? senderUid,
}) {
  final senderTransferId = request.senderTransferId;
  final transferId =
      senderTransferId ?? '${DateTime.now().millisecondsSinceEpoch}_recv';
  controller._addTransfer(transferId, request.fileName ?? '', isDownload: true);
  controller._update(transferId, status: 'Waiting for sender...');
  controller._telemetry.start(transferId, type: 'friend_receive', context: {
    'senderUid': request.senderId,
    'fileName': request.fileName,
    'fileSize': request.fileSize,
  });

  if (senderUid != null && senderTransferId != null) {
    _watchFriendShareProgress(
      controller,
      requestId: requestId,
      senderUid: senderUid,
      localTransferId: transferId,
      remoteTransferId: senderTransferId,
      fileName: request.fileName ?? '',
    );
    return;
  }

  _markFriendShareMissingSender(
    controller,
    requestId: requestId,
    transferId: transferId,
  );
}

void _watchFriendShareProgress(
  FriendShareController controller, {
  required String requestId,
  required String senderUid,
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
}) {
  controller._progressService.watchProgress(
    senderUid: senderUid,
    transferId: remoteTransferId,
    onProgress: (p) => controller._update(localTransferId, progress: p),
    onStatus: (status) => _handleFriendShareProgressStatus(
      controller,
      requestId: requestId,
      localTransferId: localTransferId,
      remoteTransferId: remoteTransferId,
      fileName: fileName,
      status: status,
    ),
    onError: (Object error) => _handleFriendShareProgressWatchError(
      controller,
      requestId: requestId,
      localTransferId: localTransferId,
      remoteTransferId: remoteTransferId,
      error: error,
    ),
  );
}

void _handleFriendShareProgressStatus(
  FriendShareController controller, {
  required String requestId,
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
  required String status,
}) {
  if (status == 'done') {
    controller._update(localTransferId, status: 'Completed', progress: 1.0);
    if (Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>().completeTransferNotification(
        transferId: remoteTransferId,
        fileName: fileName,
        isDownload: true,
      );
    }
    controller._progressService.cancelWatch(remoteTransferId);
    controller._scheduleCleanup(localTransferId);
    controller._telemetry.end(localTransferId, 'completed');
    controller._releaseTransferAdmissionFor(
      requestId,
      reason: 'friend_receive_done',
    );
    return;
  }

  if (status == 'cancelled') {
    controller._update(localTransferId, status: 'Cancelled');
    if (Get.isRegistered<NotificationService>()) {
      Get.find<NotificationService>()
          .cancelTransferNotification(remoteTransferId);
    }
    controller._progressService.cancelWatch(remoteTransferId);
    controller._scheduleCleanup(localTransferId);
    controller._telemetry.end(localTransferId, 'cancelled');
    controller._releaseTransferAdmissionFor(
      requestId,
      reason: 'friend_receive_cancelled',
    );
    return;
  }

  controller._update(localTransferId, status: 'Receiving...');
}

void _handleFriendShareProgressWatchError(
  FriendShareController controller, {
  required String requestId,
  required String localTransferId,
  required String remoteTransferId,
  required Object error,
}) {
  if (Get.isRegistered<NotificationService>()) {
    Get.find<NotificationService>().cancelTransferNotification(
      remoteTransferId,
    );
  }
  controller._update(
    localTransferId,
    status: 'Transfer unavailable',
    detail: controller._progressService.isPermissionDeniedReadError(error)
        ? 'Permission denied while reading sender progress.'
        : 'Could not read sender progress.',
  );
  controller._scheduleCleanup(localTransferId);
  controller._telemetry.end(localTransferId, 'failed', data: {
    'reason': 'progress_watch_failed',
    'error': error.toString(),
  });
  controller._releaseTransferAdmissionFor(
    requestId,
    reason: 'friend_receive_progress_watch_failed',
  );
}

void _markFriendShareMissingSender(
  FriendShareController controller, {
  required String requestId,
  required String transferId,
}) {
  controller._update(transferId, status: 'Failed: missing sender info');
  controller._scheduleCleanup(transferId);
  controller._telemetry.end(
    transferId,
    'failed',
    data: {'reason': 'missing sender info'},
  );
  controller._releaseTransferAdmissionFor(
    requestId,
    reason: 'friend_receive_missing_sender',
  );
}
