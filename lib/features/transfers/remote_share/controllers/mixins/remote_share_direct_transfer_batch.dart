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
  final expectedSelfTransfer = _shouldSkipDirectTransferChecksum(
    controller,
    targetUid: targetUid,
    sameLocalNetwork: sameLocalNetworkHint == true,
  );
  if (!expectedSelfTransfer && entries.isNotEmpty) {
    _primeDirectTransferChecksum(entries.first);
  }

  final senderDeviceId = controller._deviceService.currentDeviceId;
  final reservationService =
      Zap.isRegistered<TransferSessionReservationService>()
          ? Zap.find<TransferSessionReservationService>()
          : null;
  if (reservationService != null &&
      senderDeviceId != null &&
      senderDeviceId.isNotEmpty) {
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

  DirectTransferConnection? connection;
  var keepWarm = false;
  try {
    connection = await controller._directTransferService.connectToTarget(
      target: runtime.target,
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

    await Future.wait([
      for (final entry in runtime.entries)
        controller._progressService.createProgressNode(
          transferId: entry.transferId,
          recipientUid: targetUid,
          fileName: entry.file.name,
          fileSize: entry.file.size,
          routeKind: connection.routeKind,
          connectionSubtype: connection.connectionSubtype,
        ),
    ]);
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

    if (connection.lanPeer != null && connection.lanSecret != null &&
        Zap.isRegistered<LocalNearbyService>()) {
      var sent = false;
      var uploadStarted = false;
      try {
        sent = await Zap.find<LocalNearbyService>().sendFilesToPeer(
          connection.lanPeer!,
          runtime.entries.map((entry) => entry.file).toList(growable: false),
          transferIds: runtime.entryIds,
          friendSessionId: connection.sessionId,
          friendSecret: connection.lanSecret,
          handshakeTimeout: const Duration(seconds: 7),
          silentFailure: true,
          onTransferStarted: () => uploadStarted = true,
        );
      } catch (error) {
        Zap.log('Remote friend LAN attempt failed: $error');
      }
      if (sent) {
        for (final entry in runtime.entries) {
          runtime.remainingIds.remove(entry.transferId);
          await controller._progressService.markDone(entry.transferId);
          controller._updateTransfer(entry.transferId,
              status: 'Completed', progress: 1.0,
              phase: TransferUiPhase.completed);
          controller._clearRemoteRecovery([entry.transferId]);
          controller._scheduleTransferCleanup(entry.transferId);
          controller._telemetry.end(entry.transferId, 'completed');
        }
        return;
      }
      if (uploadStarted) {
        throw StateError('Local transfer started but did not complete. Retry it on the same network.');
      }
      await controller._directTransferService.closeConnection(
        connection: connection, reason: 'friend_lan_failed',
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
  } on TimeoutException {
    final failedEntries = runtime.remainingEntries();
    for (final entry in failedEntries) {
      await controller._progressService.markFailed(
        entry.transferId,
        'Connection timed out. Please retry.',
      );
    }
    runtime.failRemaining(
      failedEntries: failedEntries,
      status: 'Failed (connect)',
      detail: 'Connection timed out. Please retry.',
      telemetryEnd: 'timeout',
      toastTitle: 'Connection timed out',
      toastDetail: 'Check your network and try again.',
    );
  } on StateError catch (e) {
    final failedEntries = runtime.remainingEntries();
    for (final entry in failedEntries) {
      await controller._progressService.markFailed(entry.transferId, e.message);
    }
    runtime.failRemaining(
      failedEntries: failedEntries,
      status: 'Failed (prepare)',
      detail: e.message,
      telemetryEnd: 'failed',
    );
  } catch (e) {
    final failedEntries = runtime.remainingEntries();
    for (final entry in failedEntries) {
      await controller._progressService.markFailed(
        entry.transferId,
        e.toString(),
      );
    }
    runtime.failRemaining(
      failedEntries: failedEntries,
      status: 'Failed (send)',
      detail: e.toString(),
      telemetryEnd: 'failed',
      toastTitle: 'Transfer failed',
    );
  } finally {
    if (connection != null && !keepWarm) {
      await controller._directTransferService.closeConnection(
        connection: connection,
        reason: 'direct_batch_finished',
      );
    }
  }
}
