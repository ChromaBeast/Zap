part of '../friend_share_workflow.dart';

void _watchFriendShareAcceptedFiles(
  FriendShareWorkflow controller, {
  String? requestId,
  required String? senderUid,
  required String? senderLabel,
  required List<TransferRequestFile> files,
}) {
  if (requestId != null) {
    controller._transfers.remove(controller._requestTransferId(requestId));
  }
  for (var i = 0; i < files.length; i += 1) {
    final file = files[i];
    final localId = file.senderTransferId ??
        'fs_recv_${DateTime.now().millisecondsSinceEpoch}_$i';
    controller._addTransfer(
      localId,
      file.fileName,
      isDownload: true,
      targetLabel: senderLabel ?? senderUid,
      batchIndex: i + 1,
      batchCount: files.length,
      phase: TransferUiPhase.waiting,
    );
    controller._update(
      localId,
      status: 'Waiting for sender…',
      targetLabel: senderLabel ?? senderUid,
      batchIndex: i + 1,
      batchCount: files.length,
      phase: TransferUiPhase.waiting,
    );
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
        senderUid: senderUid,
        localTransferId: localId,
        remoteTransferId: file.senderTransferId!,
        fileName: file.fileName,
      );
    } else {
      _markFriendShareMissingSender(
        controller,
        transferId: localId,
      );
    }
  }
}

void _watchFriendShareSingleFile(
  FriendShareWorkflow controller, {
  required TransferRequest request,
  required String? senderUid,
  required String? senderLabel,
}) {
  final senderTransferId = request.senderTransferId;
  final transferId =
      senderTransferId ?? 'fs_recv_${DateTime.now().millisecondsSinceEpoch}';
  controller._transfers.remove(controller._requestTransferId(request.id));
  controller._addTransfer(
    transferId,
    request.fileName ?? '',
    isDownload: true,
    targetLabel: senderLabel ?? senderUid,
    batchIndex: 1,
    batchCount: 1,
    phase: TransferUiPhase.waiting,
  );
  controller._update(
    transferId,
    status: 'Waiting for sender…',
    targetLabel: senderLabel ?? senderUid,
    batchIndex: 1,
    batchCount: 1,
    phase: TransferUiPhase.waiting,
  );
  controller._telemetry.start(transferId, type: 'friend_receive', context: {
    'senderUid': request.senderId,
    'fileName': request.fileName,
    'fileSize': request.fileSize,
  });

  if (senderUid != null && senderTransferId != null) {
    _watchFriendShareProgress(
      controller,
      senderUid: senderUid,
      localTransferId: transferId,
      remoteTransferId: senderTransferId,
      fileName: request.fileName ?? '',
    );
    return;
  }

  _markFriendShareMissingSender(
    controller,
    transferId: transferId,
  );
}

void _watchFriendShareProgress(
  FriendShareWorkflow controller, {
  required String senderUid,
  required String localTransferId,
  required String remoteTransferId,
  required String fileName,
}) {
  controller._transferRuntimeOwners[localTransferId] = senderUid;
  unawaited(controller._runtimeWatchHandles.remove(localTransferId)?.cancel() ??
      Future<void>.value());
  controller._runtimeWatchHandles[localTransferId] =
      controller._progressService.watchRuntime(
    senderUid: senderUid,
    transferId: remoteTransferId,
    onSnapshot: (snapshot) {
      final current = controller._transfers[localTransferId];
      if (current != null && current.phase.isTerminal) {
        return;
      }
      controller._update(
        localTransferId,
        progress: snapshot.progress,
        status: transferRuntimeStatusLabel(snapshot),
        detail: snapshot.failureReason,
        transferredBytes: snapshot.bytesTransferred,
        totalBytes: snapshot.totalBytes,
        etaRemaining: snapshot.progress >= 1.0
            ? Duration.zero
            : controller._etaRemainingForProgress(
                localTransferId,
                snapshot.progress,
              ),
        phase: transferRuntimeUiPhase(snapshot),
      );
      controller._setLiveCancelAction(localTransferId);
      _handleFriendShareProgressStatus(
        controller,
        localTransferId: localTransferId,
        remoteTransferId: remoteTransferId,
        fileName: fileName,
        status: snapshot.status,
        stage: snapshot.stage,
      );
    },
    onError: (Object error) => _handleFriendShareProgressWatchError(
      controller,
      localTransferId: localTransferId,
      remoteTransferId: remoteTransferId,
      error: error,
    ),
    timeout: const Duration(seconds: 120),
  );
}
