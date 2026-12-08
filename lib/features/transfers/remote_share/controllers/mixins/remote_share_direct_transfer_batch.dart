part of '../remote_share_workflow.dart';

Future<void> _sendDirectFilesToTargetBatch(
  _RemoteShareStateMixin controller, {
  required List<ShareableFile> files,
  required String targetUid,
  required String targetDeviceId,
  required String displayName,
  required String telemetryType,
  required DirectTransferPreference preference,
  bool? sameLocalNetworkHint,
  List<String>? transferIds,
  String? friendRequestId,
  DirectTransferConnection? preparedConnection,
}) async {
  if (files.isEmpty) return;
  final runtime = _startDirectBatch(
    controller,
    files: files,
    targetUid: targetUid,
    targetDeviceId: targetDeviceId,
    displayName: displayName,
    telemetryType: telemetryType,
    preference: preference,
    sameLocalNetworkHint: sameLocalNetworkHint,
    transferIds: transferIds,
    friendRequestId: friendRequestId,
  );

  // Start creating the runtime nodes before connecting: connect status and
  // `session_created` callbacks mark them connecting while the connection is
  // still being set up, and an update() on a missing node is rejected by the
  // rules. RTDB applies this client's writes in order, so issuing the sets
  // first is enough; they are awaited once the connection is up.
  final progressNodesCreated =
      _createBatchProgressNodes(controller, runtime, targetUid);
  DirectTransferConnection? connection = preparedConnection;
  var keepWarm = false;
  try {
    connection ??= await _connectBatchTarget(controller, runtime);

    if (preparedConnection != null) {
      _bindPreparedBatchConnection(controller, runtime, connection);
    }

    await progressNodesCreated;
    await _markBatchConnecting(controller, runtime, connection);

    if (connection.lanPeer != null &&
        connection.lanSecret != null &&
        Zap.isRegistered<LocalNearbyService>()) {
      if (await _tryFriendLanBatch(controller, runtime, connection)) return;
      await controller._directTransferService.closeConnection(
        connection: connection,
        reason: 'friend_lan_failed',
      );
      connection = await _reconnectBatchOverWebRtc(controller, runtime);
    }

    final completed = await _sendDirectTransferEntries(runtime, connection);
    if (!completed) return;

    keepWarm = true;
    await controller._directTransferService
        .retainConnection(target: runtime.target, connection: connection);
  } on WebRTCTransferCancelledException catch (e) {
    await _cancelRemainingBatch(controller, runtime, e);
    if (preparedConnection != null) rethrow;
  } catch (e) {
    await _failRemainingBatch(runtime, e);
    if (preparedConnection != null) rethrow;
  } finally {
    if (connection != null && !keepWarm) {
      await controller._directTransferService.closeConnection(
        connection: connection,
        reason: 'direct_batch_finished',
      );
    }
  }
}

/// Sends the batch to the friend's LAN peer. True when it is finished (sent or
/// cancelled) and WebRTC must not run; false to fall back to WebRTC.
Future<bool> _tryFriendLanBatch(
  _RemoteShareStateMixin controller,
  _DirectTransferBatchRuntime runtime,
  DirectTransferConnection connection,
) async {
  var sent = false, cancelled = false, uploadStarted = false;
  var completedIds = const <String>{};
  try {
    // A terminal result (receiver accepted, rejected, or may still be
    // deciding) must not fall back: WebRTC would deliver the batch twice.
    final result =
        await Zap.find<LocalNearbyService>().sendFilesToPeerWithResult(
      connection.lanPeer!,
      runtime.entries.map((entry) => entry.file).toList(growable: false),
      transferIds: runtime.entryIds,
      friendSessionId: connection.sessionId,
      friendSecret: connection.lanSecret,
      handshakeTimeout: const Duration(seconds: 7),
      silentFailure: true,
      onTransferStarted: () => uploadStarted = true,
    );
    sent = result.started;
    cancelled = result.cancelled;
    completedIds = result.completedIds;
    if (result.terminalFailure) uploadStarted = true;
  } catch (error) {
    Zap.log('Remote friend LAN attempt failed: $error');
  }
  if (sent || cancelled) {
    for (final entry in runtime.entries) {
      // A cancel keeps files that already arrived and never falls back.
      if (!sent && !completedIds.contains(entry.transferId)) continue;
      runtime.remainingIds.remove(entry.transferId);
      await controller._progressService.markDone(entry.transferId);
      controller._updateTransfer(entry.transferId,
          status: 'Completed', progress: 1.0, phase: TransferUiPhase.completed);
      controller._clearRemoteRecovery([entry.transferId]);
      controller._scheduleTransferCleanup(entry.transferId);
      controller._telemetry.end(entry.transferId, 'completed');
    }
    await runtime.cancelRemaining();
    return true;
  }
  if (uploadStarted) {
    throw StateError(
        'Local transfer started but did not complete. Retry it on the same network.');
  }
  return false;
}
