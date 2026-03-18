part of '../webrtc_manager.dart';

extension WebRTCConnectionHandlerWait on WebRTCManager {
  Future<void> waitUntilConnected({int timeoutSeconds = 30}) async {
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
