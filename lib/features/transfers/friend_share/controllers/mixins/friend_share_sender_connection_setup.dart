part of '../friend_share_workflow.dart';

extension FriendShareSenderConnectionSetup on FriendShareWorkflow {
  Future<void> _establishConnectionAndSend(
    String friendUid,
    String acceptedDeviceId,
    List<_BatchFileDescriptor> files, {
    required String requestId,
    String? friendName,
  }) async {
    final target = DirectTransferTarget(
      recipientUid: friendUid,
      recipientDeviceId: acceptedDeviceId,
      displayName: friendUid,
      preference: DirectTransferPreference.auto,
      friendRequestId: requestId,
    );
    for (final desc in files) {
      _telemetry.event(desc.transferId, 'sender_connect_started', data: {
        'targetDeviceId': acceptedDeviceId,
        'targetUid': friendUid,
      });
    }
    var connection = await _directTransferService.connectToTarget(
      target: target,
      // LAN selection is owned by SmartTransferCoordinator before this remote queue.
      allowLan: false,
      onStatus: (status, {detail}) {
        for (final desc in files) {
          _update(
            desc.transferId,
            status: status,
            detail: detail,
            targetLabel: desc.targetLabel,
            batchIndex: desc.batchIndex,
            batchCount: desc.batchCount,
            phase: status.toLowerCase().contains('wait')
                ? TransferUiPhase.waiting
                : status.toLowerCase().contains('connect')
                    ? TransferUiPhase.preparing
                    : status.toLowerCase().contains('send')
                        ? TransferUiPhase.transferring
                        : null,
          );
          if (_transferSessionIds.containsKey(desc.transferId)) {
            _setLiveCancelAction(desc.transferId);
          }
          final transfer = _transfers[desc.transferId];
          if (transfer != null && !transfer.phase.isTerminal) {
            unawaited(_progressService.markConnecting(desc.transferId));
          }
        }
      },
      onEvent: (event, {data}) {
        _telemetry.event(files.first.transferId, event, data: data ?? const {});
        if (event == 'webrtc_connected') {
          for (final desc in files) {
            _telemetry.event(
              desc.transferId,
              'data_channel_open',
              data: data ?? const {},
            );
          }
        }
        final sessionId = data?['sessionId'] as String?;
        if (event == 'session_created' &&
            sessionId != null &&
            sessionId.isNotEmpty) {
          for (final desc in files) {
            _transferSessionIds[desc.transferId] = sessionId;
            _setLiveCancelAction(desc.transferId);
          }
          final first = files.first;
          _webRTCManager.bindOutgoingTransferToSession(
            transferSessionId: sessionId,
            transferId: first.transferId,
            fileName: first.file.name,
            fileSize: first.file.size,
            sourcePath: first.file.path,
            relativePath: first.file.normalizedRelativePath,
            sha256: first.checksumSha256,
          );
        }
      },
    );
    if (connection.lanPeer != null &&
        connection.lanSecret != null &&
        Zap.isRegistered<LocalNearbyService>()) {
      final nearby = Zap.find<LocalNearbyService>();
      _lanTransferIds.addAll(files.map((file) => file.transferId));
      var sent = false;
      var uploadStarted = false;
      var cancelled = false;
      var completedIds = const <String>{};
      try {
        // A terminal result (receiver accepted, rejected, or may still be
        // deciding) must not fall back: WebRTC would deliver the batch twice.
        final result = await nearby.sendFilesToPeerWithResult(
          connection.lanPeer!,
          files.map((file) => file.file).toList(growable: false),
          transferIds:
              files.map((file) => file.transferId).toList(growable: false),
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
        Zap.log('Friend LAN attempt failed: $error');
      } finally {
        _lanTransferIds.removeAll(files.map((file) => file.transferId));
      }
      if (sent || cancelled) {
        // A cancel keeps files that already arrived and never falls back.
        for (final desc in files) {
          if (!sent && !completedIds.contains(desc.transferId)) {
            await _progressService.markCancelled(desc.transferId);
            _clearFriendRecovery([desc.transferId]);
            _handleTransferFinalized(WebRTCTransferFinalization(
                transferId: desc.transferId,
                status: 'cancelled',
                detail: AppCopy.text('ui7cbb7401')));
            continue;
          }
          await _progressService.markDone(desc.transferId);
          _update(desc.transferId,
              status: 'Completed',
              progress: 1.0,
              targetLabel: desc.targetLabel,
              batchIndex: desc.batchIndex,
              batchCount: desc.batchCount,
              phase: TransferUiPhase.completed);
          _clearFriendRecovery([desc.transferId]);
          _scheduleCleanup(desc.transferId);
          _releaseTransferAdmissionFor(desc.transferId,
              reason: 'friend_lan_completed');
          _telemetry.end(desc.transferId, 'completed', data: {
            'targetDeviceId': acceptedDeviceId,
            'route': 'friend_lan',
          });
        }
        return;
      }
      if (uploadStarted) {
        throw StateError(
            'Local transfer started but did not complete. Retry it on the same network.');
      }
      await _directTransferService.closeConnection(
        connection: connection,
        reason: 'friend_lan_failed',
      );
      final fallbackTarget = DirectTransferTarget(
        recipientUid: friendUid,
        recipientDeviceId: acceptedDeviceId,
        displayName: friendUid,
      );
      connection = await _directTransferService.connectToTarget(
        target: fallbackTarget,
        allowLan: false,
        onStatus: (status, {detail}) {
          for (final desc in files) {
            _update(desc.transferId,
                status: status,
                detail: detail,
                phase: TransferUiPhase.preparing);
          }
        },
        onEvent: (event, {data}) {
          final sessionId = data?['sessionId'] as String?;
          if (event == 'session_created' && sessionId != null) {
            for (final desc in files) {
              _transferSessionIds[desc.transferId] = sessionId;
            }
            final first = files.first;
            _webRTCManager.bindOutgoingTransferToSession(
              transferSessionId: sessionId,
              transferId: first.transferId,
              fileName: first.file.name,
              fileSize: first.file.size,
              sourcePath: first.file.path,
              relativePath: first.file.normalizedRelativePath,
              sha256: first.checksumSha256,
            );
          }
        },
      );
    }
    for (final desc in files) {
      await _progressService.markConnecting(
        desc.transferId,
        routeKind: connection.routeKind,
        connectionSubtype: connection.connectionSubtype,
        fallbackUsed: connection.fallbackUsed,
        fallbackChain: connection.fallbackChain,
        setupLatencyMs: connection.setupLatencyMs,
        tuningProfile: connection.connectionProfile.name,
      );
    }
    var keepWarm = false;
    try {
      final allSucceeded = await _streamFilesOverConnection(
        files,
        friendUid,
        acceptedDeviceId,
        connection.sessionId,
        friendName: friendName,
      );
      if (allSucceeded) {
        keepWarm = true;
        await _directTransferService.retainConnection(
          target: target,
          connection: connection,
        );
      }
    } finally {
      if (!keepWarm) {
        await _directTransferService.closeConnection(
          connection: connection,
          reason: 'friend_batch_finished',
        );
      }
    }
  }
}
