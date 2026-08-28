part of '../friend_share_workflow.dart';

extension FriendShareSenderConnectionSetup on FriendShareWorkflow {
  Future<void> _establishConnectionAndSend(
    String friendUid,
    String acceptedDeviceId,
    List<_BatchFileDescriptor> files, {
    String? friendName,
  }) async {
    final target = DirectTransferTarget(
      recipientUid: friendUid,
      recipientDeviceId: acceptedDeviceId,
      displayName: friendUid,
      preference: DirectTransferPreference.auto,
    );
    for (final desc in files) {
      _telemetry.event(desc.transferId, 'sender_connect_started', data: {
        'targetDeviceId': acceptedDeviceId,
        'targetUid': friendUid,
      });
    }
    final connection = await _directTransferService.connectToTarget(
      target: target,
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
