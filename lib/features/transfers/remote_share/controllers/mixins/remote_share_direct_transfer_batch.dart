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
          'batchSize': entries.length,
        });
      }
    }),
  );

  // Start creating the runtime nodes before connecting: connect status and
  // `session_created` callbacks mark them connecting while the connection is
  // still being set up, and an update() on a missing node is rejected by the
  // rules. RTDB applies this client's writes in order, so issuing the sets
  // first is enough; they are awaited once the connection is up.
  final progressNodesCreated = Future.wait([
    for (final entry in runtime.entries)
      controller._progressService.createProgressNode(
        transferId: entry.transferId,
        recipientUid: targetUid,
        fileName: entry.file.name,
        fileSize: entry.file.size,
      ),
  ])
    ..ignore();
  DirectTransferConnection? connection = preparedConnection;
  var keepWarm = false;
  try {
    connection ??= await controller._directTransferService.connectToTarget(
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

    if (preparedConnection != null) {
      _bindPreparedBatchConnection(controller, runtime, connection);
    }

    await progressNodesCreated;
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

    if (connection.lanPeer != null &&
        connection.lanSecret != null &&
        Zap.isRegistered<LocalNearbyService>()) {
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
              status: 'Completed',
              progress: 1.0,
              phase: TransferUiPhase.completed);
          controller._clearRemoteRecovery([entry.transferId]);
          controller._scheduleTransferCleanup(entry.transferId);
          controller._telemetry.end(entry.transferId, 'completed');
        }
        await runtime.cancelRemaining();
        return;
      }
      if (uploadStarted) {
        throw StateError(
            'Local transfer started but did not complete. Retry it on the same network.');
      }
      await controller._directTransferService.closeConnection(
        connection: connection,
        reason: 'friend_lan_failed',
      );
      connection = await controller._directTransferService.connectToTarget(
        target: DirectTransferTarget(
          recipientUid: targetUid,
          recipientDeviceId: targetDeviceId,
          displayName: displayName,
          preference: preference,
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

    final completed = await _sendDirectTransferEntries(runtime, connection);
    if (!completed) return;

    keepWarm = true;
    await controller._directTransferService
        .retainConnection(target: runtime.target, connection: connection);
  } on WebRTCTransferCancelledException catch (e) {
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
    if (preparedConnection != null) rethrow;
  } on TimeoutException {
    await runtime.failRemaining(
      failedEntries: runtime.remainingEntries(),
      status: 'Failed (connect)',
      detail: AppCopy.text('uif93b3e8e'),
      failureReason: TransferFailureReason.timeout,
      telemetryEnd: 'timeout',
      toastTitle: 'Connection timed out',
      toastDetail: 'Check your network and try again.',
    );
    if (preparedConnection != null) rethrow;
  } on StateError catch (e) {
    await runtime.failRemaining(
      failedEntries: runtime.remainingEntries(),
      status: 'Failed (prepare)',
      detail: e.message,
      telemetryEnd: 'failed',
    );
    if (preparedConnection != null) rethrow;
  } catch (e) {
    await runtime.failRemaining(
      failedEntries: runtime.remainingEntries(),
      status: 'Failed (send)',
      detail: e.toString(),
      telemetryEnd: 'failed',
      toastTitle: 'Transfer failed',
    );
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
