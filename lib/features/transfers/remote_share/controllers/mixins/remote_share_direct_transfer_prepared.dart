part of '../remote_share_workflow.dart';

void _reservePreparedBatchSession(
  _RemoteShareStateMixin controller,
  String targetUid,
  String targetDeviceId,
) {
  final senderDeviceId = controller._deviceService.currentDeviceId;
  final reservationService =
      Zap.isRegistered<TransferSessionReservationService>()
          ? Zap.find<TransferSessionReservationService>()
          : null;
  if (reservationService == null ||
      senderDeviceId == null ||
      senderDeviceId.isEmpty) {
    return;
  }
  unawaited(() async {
    try {
      await reservationService.reserveSession(
        recipientUid: targetUid,
        recipientDeviceId: targetDeviceId,
        senderDeviceId: senderDeviceId,
      );
    } catch (error) {
      Zap.log('RemoteShare: session reservation failed: $error');
    }
  }());
}

void _primePreparedBatchChecksum(
  _RemoteShareStateMixin controller,
  String targetUid,
  bool sameLocalNetwork,
  List<_DirectTransferBatchEntry> entries,
) {
  if (entries.isNotEmpty &&
      !_shouldSkipDirectTransferChecksum(
        controller,
        targetUid: targetUid,
        sameLocalNetwork: sameLocalNetwork,
      )) {
    _primeDirectTransferChecksum(entries.first);
  }
}

void _bindPreparedBatchConnection(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
  DirectTransferConnection connection,
) {
  for (final transferId in runtime.entryIds) {
    controller._transferSessionIds[transferId] = connection.sessionId;
    controller._setLiveCancelAction(transferId);
  }
  final first = runtime.entries.first;
  controller._webRTCManager.bindOutgoingTransferToSession(
    transferSessionId: connection.sessionId,
    transferId: first.transferId,
    fileName: first.file.name,
    fileSize: first.file.size,
    sourcePath: first.file.path,
    relativePath: first.file.normalizedRelativePath,
  );
}
