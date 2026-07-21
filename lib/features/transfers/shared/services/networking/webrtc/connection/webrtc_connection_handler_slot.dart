part of '../webrtc_manager.dart';

Map<String, dynamic> buildWebRTCPhaseTelemetry({
  required String phase,
  int? elapsedMs,
  int? timeoutSeconds,
  String? blockingSessionId,
  bool? contended,
  bool? cacheHit,
  int? cacheAgeMs,
  String? turnServerGroup,
  String? turnRegion,
  int? turnUrlCount,
  int? iceCandidatePoolSize,
  String? iceTransportPolicy,
  bool? forceRelay,
  bool? allowPrivateHostCandidates,
  String? connectionProfile,
  String? peerState,
  String? iceState,
  String? dataChannelState,
}) {
  return {
    'phase': phase,
    if (elapsedMs != null) 'elapsedMs': elapsedMs,
    if (timeoutSeconds != null) 'timeoutSeconds': timeoutSeconds,
    if (blockingSessionId != null) 'blockingSessionId': blockingSessionId,
    if (contended != null) 'contended': contended,
    if (cacheHit != null) 'cacheHit': cacheHit,
    if (cacheAgeMs != null) 'cacheAgeMs': cacheAgeMs,
    if (turnServerGroup != null) 'turnServerGroup': turnServerGroup,
    if (turnRegion != null) 'turnRegion': turnRegion,
    if (turnUrlCount != null) 'turnUrlCount': turnUrlCount,
    if (iceCandidatePoolSize != null)
      'iceCandidatePoolSize': iceCandidatePoolSize,
    if (iceTransportPolicy != null) 'iceTransportPolicy': iceTransportPolicy,
    if (forceRelay != null) 'forceRelay': forceRelay,
    if (allowPrivateHostCandidates != null)
      'allowPrivateHostCandidates': allowPrivateHostCandidates,
    if (connectionProfile != null) 'connectionProfile': connectionProfile,
    if (peerState != null) 'peerState': peerState,
    if (iceState != null) 'iceState': iceState,
    if (dataChannelState != null) 'dataChannelState': dataChannelState,
  };
}

extension WebRTCConnectionHandlerSlot on WebRTCManager {
  Future<void> waitForConnectionSlot({
    required String transferSessionId,
    int timeoutSeconds = 90,
  }) async {
    _throwIfTransferCancelled(transferSessionId);
    bool hasConflictingActiveSession() =>
        hasConflictingSession(transferSessionId);

    if (!hasConflictingActiveSession()) {
      _logTransferState('wait_connection_slot_completed',
          transferId: transferSessionId,
          data: buildWebRTCPhaseTelemetry(
            phase: 'wait_connection_slot_completed',
            elapsedMs: 0,
            timeoutSeconds: timeoutSeconds,
            contended: false,
          ));
      return;
    }

    final blockingSessionId = _blockingTransferSessionId(transferSessionId);
    final waitStopwatch = Stopwatch()..start();
    _logTransferState('wait_connection_slot_started',
        transferId: transferSessionId,
        data: {
          ...buildWebRTCPhaseTelemetry(
            phase: 'wait_connection_slot_started',
            elapsedMs: 0,
            timeoutSeconds: timeoutSeconds,
            blockingSessionId: blockingSessionId,
            contended: true,
          ),
        });

    final deadline = DateTime.now().add(Duration(seconds: timeoutSeconds));
    while (hasConflictingActiveSession()) {
      _throwIfTransferCancelled(transferSessionId);
      if (DateTime.now().isAfter(deadline)) {
        waitStopwatch.stop();
        _logTransferState('wait_connection_slot_timed_out',
            transferId: transferSessionId,
            data: {
              ...buildWebRTCPhaseTelemetry(
                phase: 'wait_connection_slot_timed_out',
                elapsedMs: waitStopwatch.elapsedMilliseconds,
                timeoutSeconds: timeoutSeconds,
                blockingSessionId:
                    _blockingTransferSessionId(transferSessionId),
                contended: true,
              ),
            });
        throw TimeoutException(
            'Timed out waiting for an available WebRTC session slot.');
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }

    waitStopwatch.stop();
    _logTransferState('wait_connection_slot_completed',
        transferId: transferSessionId,
        data: {
          ...buildWebRTCPhaseTelemetry(
            phase: 'wait_connection_slot_completed',
            elapsedMs: waitStopwatch.elapsedMilliseconds,
            timeoutSeconds: timeoutSeconds,
            blockingSessionId: blockingSessionId,
            contended: true,
          ),
        });
  }
}
