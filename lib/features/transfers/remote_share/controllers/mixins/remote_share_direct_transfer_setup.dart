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
    final existingIndex = controller._activeRemoteTransfers
        .indexWhere((transfer) => transfer.id == effectiveTransferId);
    if (existingIndex == -1) {
      controller._addTransfer(ActiveTransfer(
        id: effectiveTransferId,
        fileName: files[i].name,
        status: 'Preparing...',
        progress: 0.0,
        isDownload: false,
        targetLabel: displayName,
        batchIndex: i + 1,
        batchCount: files.length,
        phase: TransferUiPhase.preparing,
      ));
    } else {
      controller._updateTransfer(
        effectiveTransferId,
        status: 'Preparing...',
        targetLabel: displayName,
        batchIndex: i + 1,
        batchCount: files.length,
        phase: TransferUiPhase.preparing,
      );
    }
    controller._telemetry
        .start(effectiveTransferId, type: telemetryType, context: {
      'batchId': batchId,
      'targetUid': targetUid,
      'targetDeviceId': targetDeviceId,
      'targetDisplayName': displayName,
      'fileName': files[i].name,
      'fileSize': files[i].size,
      'preference': preference.name,
      'batchSize': files.length,
      'batchIndex': i + 1,
      if (sameLocalNetworkHint != null)
        'sameLocalNetworkHint': sameLocalNetworkHint,
    });
    if (AppResources.isRegistered<TransferHistoryMetadataService>()) {
      AppResources.find<TransferHistoryMetadataService>().stageTransfer(
        TransferHistoryMetadata(
          historyId: effectiveTransferId,
          transferId: effectiveTransferId,
          batchId: batchId,
          routeType: TransferRouteType.unknown,
          encrypted: true,
          verificationState: TransferVerificationState.none,
          receiverLabel: displayName,
          sourcePath: files[i].path,
          targetKind: TransferTargetKind.device,
          targetUid: targetUid,
          targetDeviceId: targetDeviceId,
          startedAt: DateTime.now(),
          status: 'preparing',
        ),
      );
    }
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
