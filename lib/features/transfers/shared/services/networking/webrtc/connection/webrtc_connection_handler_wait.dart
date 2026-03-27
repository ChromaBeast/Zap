part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerWait on WebRTCManager {
  Future<void> waitForConnectionSlot({
    required String transferSessionId,
    int timeoutSeconds = 90,
  }) async {
    bool hasConflictingActiveSession() {
      if (_activeTransferSessionId == null ||
          _activeTransferSessionId == transferSessionId) {
        return false;
      }
      final peerState = _peerConnection?.connectionState;
      final dataState = _dataChannel?.state;
      final livePeer = _peerConnection != null &&
          peerState != RTCPeerConnectionState.RTCPeerConnectionStateClosed &&
          peerState != RTCPeerConnectionState.RTCPeerConnectionStateFailed;
      final liveChannel = _dataChannel != null &&
          dataState != RTCDataChannelState.RTCDataChannelClosed;
      return livePeer || liveChannel;
    }

    if (!hasConflictingActiveSession()) return;

    final blockingSessionId = _activeTransferSessionId;
    _logTransferState('wait_connection_slot_started',
        transferId: transferSessionId,
        data: {
          'blockingSessionId': blockingSessionId,
          'timeoutSeconds': timeoutSeconds,
        });

    final deadline = DateTime.now().add(Duration(seconds: timeoutSeconds));
    while (hasConflictingActiveSession()) {
      if (DateTime.now().isAfter(deadline)) {
        _logTransferState('wait_connection_slot_timed_out',
            transferId: transferSessionId,
            data: {
              'blockingSessionId': _activeTransferSessionId,
              'timeoutSeconds': timeoutSeconds,
            });
        throw TimeoutException(
            'Timed out waiting for active WebRTC session to finish.');
      }
      await Future.delayed(const Duration(milliseconds: 100));
    }

    _logTransferState('wait_connection_slot_completed',
        transferId: transferSessionId,
        data: {
          'blockingSessionId': blockingSessionId,
        });
  }

  Future<void> waitUntilConnected({
    int timeoutSeconds = 30,
    String? transferSessionId,
  }) async {
    if (transferSessionId != null) {
      _resolveSessionForTransfer(transferSessionId, activate: true);
    }
    if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
      _logTransferState('wait_open_skipped_already_open');
      return;
    }

    final completer = Completer<void>();
    Timer? pollTimer;
    Timer? timeoutTimer;
    _logTransferState('wait_open_started', data: {
      'timeoutSeconds': timeoutSeconds,
    });

    pollTimer = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (_dataChannel?.state == RTCDataChannelState.RTCDataChannelOpen) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        _logTransferState('wait_open_completed');
        if (!completer.isCompleted) completer.complete();
        return;
      }

      final peerState = _peerConnection?.connectionState;
      final iceState = _peerConnection?.iceConnectionState;
      final peerStateText = connectionState.value;
      final iceStateText = iceConnectionState.value;
      if (peerState == RTCPeerConnectionState.RTCPeerConnectionStateFailed ||
          peerState == RTCPeerConnectionState.RTCPeerConnectionStateClosed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateFailed ||
          iceState == RTCIceConnectionState.RTCIceConnectionStateClosed ||
          peerStateText.contains('Failed') ||
          peerStateText.contains('Closed') ||
          iceStateText.contains('Failed') ||
          iceStateText.contains('Closed')) {
        pollTimer?.cancel();
        timeoutTimer?.cancel();
        _logTransferState('wait_open_failed_state', data: {
          'peerState': peerState?.toString() ?? peerStateText,
          'iceState': iceState?.toString() ?? iceStateText,
        });
        if (!completer.isCompleted) {
          completer.completeError(TimeoutException(
              'WebRTC connection failed before data channel opened.'));
        }
      }
    });

    timeoutTimer = Timer(Duration(seconds: timeoutSeconds), () {
      pollTimer?.cancel();
      _logTransferState('wait_open_timed_out', data: {
        'timeoutSeconds': timeoutSeconds,
      });
      if (!completer.isCompleted) {
        completer.completeError(TimeoutException(
            'WebRTC connection timed out after ${timeoutSeconds}s'));
      }
    });

    return completer.future;
  }
}
