part of '../remote_share_workflow.dart';

/// Builds the batch runtime and does the work that must happen before the
/// connection is set up.
_DirectTransferBatchRuntime _startDirectBatch(
  _RemoteShareStateMixin controller, {
  required List<ShareableFile> files,
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  required bool? sameLocalNetworkHint,
  required List<String>? transferIds,
  required String? friendRequestId,
}) {
  final entries = _buildDirectTransferEntries(
    controller,
    files: files,
    targetUid: targetUid,
    targetDeviceId: targetDeviceId,
    displayName: displayName,
    telemetryType: telemetryType,
    preference: preference,
    sameLocalNetworkHint: sameLocalNetworkHint,
    transferIds: transferIds,
  );
  final runtime = _DirectTransferBatchRuntime(
    controller: controller,
    entries: entries,
    targetUid: targetUid,
    targetDeviceId: targetDeviceId,
    displayName: displayName,
    telemetryType: telemetryType,
    preference: preference,
    sameLocalNetworkHint: sameLocalNetworkHint,
    friendRequestId: friendRequestId,
  );

  runtime.syncBatchMetadata();
  _primePreparedBatchChecksum(
    controller,
    targetUid,
    sameLocalNetworkHint == true,
    entries,
  );

  _reservePreparedBatchSession(controller, targetUid, targetDeviceId);

  _nudgeBatchDevice(controller, runtime, targetUid, targetDeviceId);
  return runtime;
}

void _nudgeBatchDevice(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
  String targetUid,
  String targetDeviceId,
) {
  unawaited(
    controller._orchestration
        .sendDeviceNudgeIfNeeded(
      recipientUid: targetUid,
      recipientDeviceId: targetDeviceId,
      fileName: runtime.nudgeFileName,
      send: () => controller._sendSocialNudge(
        targetUid,
        targetDeviceId,
        runtime.nudgeFileName,
      ),
    )
        .then((sent) {
      if (!sent) return;
      for (final transferId in runtime.entryIds) {
        controller._telemetry.event(transferId, 'device_nudged', data: {
          'targetUid': targetUid,
          'targetDeviceId': targetDeviceId,
          'batchSize': runtime.entries.length,
        });
      }
    }),
  );
}

Future<List<void>> _createBatchProgressNodes(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
  String targetUid,
) {
  return Future.wait([
    for (final entry in runtime.entries)
      controller._progressService.createProgressNode(
        transferId: entry.transferId,
        recipientUid: targetUid,
        fileName: entry.file.name,
        fileSize: entry.file.size,
      ),
  ])
    ..ignore();
}

Future<DirectTransferConnection> _connectBatchTarget(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
) {
  return controller._directTransferService.connectToTarget(
    target: runtime.target,
    allowLan: false,
    onStatus: (status, {detail}) =>
        runtime.updateRemaining(status, detail: detail),
    onEvent: (event, {data}) {
      runtime.trackRemainingEvent(event, data: data);
      final sessionId = data?['sessionId'] as String?;
      if (event != 'session_created' ||
          sessionId == null ||
          sessionId.isEmpty) {
        return;
      }
      for (final transferId in runtime.entryIds) {
        controller._transferSessionIds[transferId] = sessionId;
        controller._setLiveCancelAction(transferId);
        unawaited(controller._progressService.markConnecting(transferId));
      }
      final currentEntry = runtime.entries.firstWhereOrNull(
        (entry) => runtime.remainingIds.contains(entry.transferId),
      );
      if (currentEntry != null) {
        controller._webRTCManager.bindOutgoingTransferToSession(
          transferSessionId: sessionId,
          transferId: currentEntry.transferId,
          fileName: currentEntry.file.name,
          fileSize: currentEntry.file.size,
          sourcePath: currentEntry.file.path,
          relativePath: currentEntry.file.normalizedRelativePath,
        );
      }
    },
  );
}

Future<void> _markBatchConnecting(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
  DirectTransferConnection connection,
) async {
  for (final entry in runtime.entries) {
    controller._watchTransferRuntime(
      transferId: entry.transferId,
      senderUid: controller._authService.currentUser?.uid ?? '',
    );
  }
  await Future.wait([
    for (final entry in runtime.entries)
      controller._progressService.markConnecting(
        entry.transferId,
        routeKind: connection.routeKind,
        connectionSubtype: connection.connectionSubtype,
        fallbackUsed: connection.fallbackUsed,
        fallbackChain: connection.fallbackChain,
        setupLatencyMs: connection.setupLatencyMs,
        tuningProfile: connection.connectionProfile.name,
      ),
  ]);
}

Future<DirectTransferConnection> _reconnectBatchOverWebRtc(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
) {
  return controller._directTransferService.connectToTarget(
    target: DirectTransferTarget(
      recipientUid: runtime.targetUid,
      recipientDeviceId: runtime.targetDeviceId,
      displayName: runtime.displayName,
      preference: runtime.preference,
    ),
    allowLan: false,
    onStatus: (status, {detail}) =>
        runtime.updateRemaining(status, detail: detail),
    onEvent: (event, {data}) {
      final sessionId = data?['sessionId'] as String?;
      if (event == 'session_created' && sessionId != null) {
        for (final transferId in runtime.entryIds) {
          controller._transferSessionIds[transferId] = sessionId;
        }
        final first = runtime.entries.first;
        controller._webRTCManager.bindOutgoingTransferToSession(
          transferSessionId: sessionId,
          transferId: first.transferId,
          fileName: first.file.name,
          fileSize: first.file.size,
          sourcePath: first.file.path,
          relativePath: first.file.normalizedRelativePath,
        );
      }
    },
  );
}

Future<void> _cancelRemainingBatch(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
  WebRTCTransferCancelledException e,
) async {
  for (final entry in runtime.remainingEntries()) {
    runtime.remainingIds.remove(entry.transferId);
    await controller._progressService.markCancelled(
      entry.transferId,
      actor: e.finalization.actor ?? 'sender',
    );
    controller._handleTransferFinalized(
      WebRTCTransferFinalization(
        transferId: entry.transferId,
        status: 'cancelled',
        detail: e.finalization.detail,
        actor: e.finalization.actor,
        reason: e.finalization.reason,
      ),
    );
  }
}

Future<void> _failRemainingBatch(
  _DirectTransferBatchRuntime runtime,
  Object error,
) async {
  final failedEntries = runtime.remainingEntries();
  if (error is TimeoutException) {
    await runtime.failRemaining(
      failedEntries: failedEntries,
      status: 'Failed (connect)',
      detail: AppCopy.text('uif93b3e8e'),
      failureReason: TransferFailureReason.timeout,
      telemetryEnd: 'timeout',
      toastTitle: 'Connection timed out',
      toastDetail: 'Check your network and try again.',
    );
  } else if (error is StateError) {
    await runtime.failRemaining(
      failedEntries: failedEntries,
      status: 'Failed (prepare)',
      detail: error.message,
      telemetryEnd: 'failed',
    );
  } else {
    await runtime.failRemaining(
      failedEntries: failedEntries,
      status: 'Failed (send)',
      detail: error.toString(),
      telemetryEnd: 'failed',
      toastTitle: 'Transfer failed',
    );
  }
}
