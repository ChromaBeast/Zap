part of '../remote_share_workflow.dart';

List<_DirectTransferBatchEntry> _buildDirectTransferEntries(
  _RemoteShareStateMixin controller, {
  required List<ShareableFile> files,
  required List<String>? transferIds,
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  bool? sameLocalNetworkHint,
}) {
  final batchSeed = DateTime.now().microsecondsSinceEpoch;
  final batchId = batchSeed.toString();
  final useProvidedIds =
      transferIds != null && transferIds.length == files.length;
  final entries = <_DirectTransferBatchEntry>[];
  for (var i = 0; i < files.length; i += 1) {
    final effectiveTransferId = useProvidedIds
        ? transferIds[i]
        : files.length == 1
            ? DateTime.now().millisecondsSinceEpoch.toString()
            : '${batchSeed}_$i';
    controller._transferCleanupTimers[effectiveTransferId]?.cancel();
    controller._transferCleanupTimers.remove(effectiveTransferId);
    controller._setTransferActions(effectiveTransferId);
    controller._currentTransferId ??= effectiveTransferId;
    // A retry reuses the failed card's id; adding resets that card in place.
    // An update could not: a terminal card ignores non-terminal updates.
    controller._addTransfer(ActiveTransfer(
      id: effectiveTransferId,
      fileName: files[i].name,
      status: 'Preparing…',
      progress: 0.0,
      isDownload: false,
      targetLabel: displayName,
      batchIndex: i + 1,
      batchCount: files.length,
      phase: TransferUiPhase.preparing,
    ));
    _startDirectTransferTracking(
      controller,
      file: files[i],
      transferId: effectiveTransferId,
      batchId: batchId,
      batchIndex: i + 1,
      batchSize: files.length,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
    );
    entries.add(_DirectTransferBatchEntry(
        file: files[i], transferId: effectiveTransferId));
  }
  controller._rememberRemoteDirectRecovery(
    files: files,
    transferIds:
        entries.map((entry) => entry.transferId).toList(growable: false),
    targetUid: targetUid,
    targetDeviceId: targetDeviceId,
    displayName: displayName,
    telemetryType: telemetryType,
    preference: preference,
    sameLocalNetworkHint: sameLocalNetworkHint,
  );
  return entries;
}

void _startDirectTransferTracking(
  _RemoteShareStateMixin controller, {
  required ShareableFile file,
  required String transferId,
  required String batchId,
  required int batchIndex,
  required int batchSize,
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  required bool? sameLocalNetworkHint,
}) {
  controller._telemetry.start(transferId, type: telemetryType, context: {
    'batchId': batchId,
    'targetUid': targetUid,
    'targetDeviceId': targetDeviceId,
    'targetDisplayName': displayName,
    'fileName': file.name,
    'fileSize': file.size,
    'preference': preference.name,
    'batchSize': batchSize,
    'batchIndex': batchIndex,
    if (sameLocalNetworkHint != null)
      'sameLocalNetworkHint': sameLocalNetworkHint,
  });
  if (Zap.isRegistered<TransferHistoryMetadataService>()) {
    Zap.find<TransferHistoryMetadataService>().stageTransfer(
      TransferHistoryMetadata(
        historyId: transferId,
        transferId: transferId,
        batchId: batchId,
        routeType: TransferRouteType.unknown,
        encrypted: true,
        verificationState: TransferVerificationState.none,
        receiverLabel: displayName,
        sourcePath: file.path,
        targetKind: TransferTargetKind.device,
        targetUid: targetUid,
        targetDeviceId: targetDeviceId,
        startedAt: DateTime.now(),
        status: 'preparing',
      ),
    );
  }
}

mixin _RemoteShareDirectTransferMixin
    on _RemoteShareStateMixin, _RemoteShareNudgeMixin {
  @override
  Future<void> _sendDirectFileToTarget({
    required ShareableFile file,
    required String targetUid,
    required String targetDeviceId,
    required String displayName,
    required String telemetryType,
    required DirectTransferPreference preference,
    bool? sameLocalNetworkHint,
    String? transferId,
    String? friendRequestId,
  }) async {
    await _sendDirectFilesToTargetBatch(
      this,
      files: [file],
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
      transferIds: transferId == null ? null : [transferId],
      friendRequestId: friendRequestId,
    );
  }
}

void _failDirectTransferEntries(
  _RemoteShareStateMixin controller,
  Iterable<_DirectTransferBatchEntry> entries, {
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  required bool? sameLocalNetworkHint,
  required String status,
  required String detail,
  TransferFailureReason? failureReason,
  required String telemetryEnd,
}) {
  for (final entry in entries) {
    controller._updateTransfer(entry.transferId,
        status: status, detail: detail, failureReason: failureReason);
    controller._updateRemoteRecovery([entry.transferId],
        status: status, detail: detail);
    _scheduleDirectTransferRetry(
      controller,
      entry,
      targetUid: targetUid,
      targetDeviceId: targetDeviceId,
      displayName: displayName,
      telemetryType: telemetryType,
      preference: preference,
      sameLocalNetworkHint: sameLocalNetworkHint,
    );
    controller._telemetry
        .end(entry.transferId, telemetryEnd, data: {'error': detail});
  }
}
