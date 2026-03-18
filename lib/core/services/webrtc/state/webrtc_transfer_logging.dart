part of '../webrtc_manager.dart';

extension WebRTCTransferLogging on WebRTCManager {
  void _logTransferState(String stage,
      {String? transferId, Map<String, dynamic>? data}) {
    final effectiveTransferId =
        transferId ?? _incomingTransferId ?? _activeTransferSessionId;
    final event = <String, dynamic>{
      'stage': stage,
      'timestamp': DateTime.now().toIso8601String(),
      if (effectiveTransferId != null) 'transferId': effectiveTransferId,
      if (_activeTransferSessionId != null)
        'sessionId': _activeTransferSessionId,
      if (_myDeviceId != null) 'myDeviceId': _myDeviceId,
      if (_remoteDeviceId != null) 'remoteDeviceId': _remoteDeviceId,
      if (_remoteUserId != null) 'remoteUserId': _remoteUserId,
      'initiator': _isInitiator,
      'connectionState': connectionState.value,
      'iceConnectionState': iceConnectionState.value,
      'iceGatheringState': iceGatheringState.value,
      'dataChannelState': dataChannelState.value,
      if (data != null) ...data,
    };
    _debugEvents.add(event);
    if (_debugEvents.length > 250) {
      _debugEvents.removeAt(0);
    }
    Get.log('TransferState: $event');

    if (effectiveTransferId != null &&
        Get.isRegistered<TransferTelemetryService>()) {
      final telemetry = Get.find<TransferTelemetryService>();
      telemetry.event(
        effectiveTransferId,
        'webrtc_$stage',
        data: {
          if (_activeTransferSessionId != null)
            'sessionId': _activeTransferSessionId,
          if (_myDeviceId != null) 'myDeviceId': _myDeviceId,
          if (_remoteDeviceId != null) 'remoteDeviceId': _remoteDeviceId,
          if (_remoteUserId != null) 'remoteUserId': _remoteUserId,
          'initiator': _isInitiator,
          'connectionState': connectionState.value,
          'iceConnectionState': iceConnectionState.value,
          'iceGatheringState': iceGatheringState.value,
          'dataChannelState': dataChannelState.value,
          if (data != null) ...data,
        },
      );
    }
  }

  String _candidateType(RTCIceCandidate candidate) {
    final value = candidate.candidate ?? '';
    final match = RegExp(r'typ ([a-zA-Z0-9]+)').firstMatch(value);
    return match?.group(1) ?? 'unknown';
  }
}
