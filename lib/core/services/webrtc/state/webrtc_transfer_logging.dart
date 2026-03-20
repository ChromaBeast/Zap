part of '../webrtc_manager.dart';

extension WebRTCTransferLogging on WebRTCManager {
  void _logTransferState(String stage,
      {String? transferId, Map<String, dynamic>? data}) {
    final effectiveTransferId =
        transferId ?? _incomingTransferId ?? _activeTransferSessionId;
    final event = WebRTCDebugEvent(
      stage: stage,
      timestamp: DateTime.now(),
      transferId: effectiveTransferId,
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
        if (turnDiagnostics.value.isNotEmpty)
          'turnDiagnostics': turnDiagnostics.value,
        if (data != null) ...data,
      },
    );
    _debugEvents.add(event);
    if (_debugEvents.length > 250) {
      _debugEvents.removeAt(0);
    }
    Get.log('TransferState: ${event.toJson()}');
    if (Get.isRegistered<TransferLogFileService>()) {
      Get.find<TransferLogFileService>()
          .appendLine('TransferState: ${event.toJson()}');
    }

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
          if (turnDiagnostics.value.isNotEmpty)
            'turnDiagnostics': turnDiagnostics.value,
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

  String _candidateProtocol(RTCIceCandidate candidate) {
    final value = candidate.candidate ?? '';
    final match =
        RegExp(r'candidate:\S+ \d+ ([a-zA-Z0-9]+) \d+').firstMatch(value);
    return match?.group(1)?.toLowerCase() ?? 'unknown';
  }

  String? _candidateRelatedAddress(RTCIceCandidate candidate) {
    final value = candidate.candidate ?? '';
    final match = RegExp(r'raddr (\S+)').firstMatch(value);
    return match?.group(1);
  }

  String buildDebugReport({String? transferId}) {
    final filtered = transferId == null
        ? _debugEvents
        : _debugEvents.where((event) => event.transferId == transferId).toList();
    final events = filtered.isNotEmpty
        ? filtered
        : _debugEvents.length <= 40
            ? List<WebRTCDebugEvent>.from(_debugEvents)
            : _debugEvents.sublist(_debugEvents.length - 40);

    final buffer = StringBuffer()
      ..writeln('UniShare WebRTC Debug Report')
      ..writeln('generatedAt=${DateTime.now().toIso8601String()}');

    if (transferId != null && transferId.isNotEmpty) {
      buffer.writeln('transferId=$transferId');
    }
    if (_activeTransferSessionId != null) {
      buffer.writeln('sessionId=$_activeTransferSessionId');
    }
    buffer.writeln('route=${currentConnectionRoute.label}');
    if (turnDiagnostics.value.isNotEmpty) {
      buffer.writeln('turn=$currentTurnDiagnostics');
    }
    buffer.writeln('connectionState=${connectionState.value}');
    buffer.writeln('iceConnectionState=${iceConnectionState.value}');
    buffer.writeln('iceGatheringState=${iceGatheringState.value}');
    buffer.writeln('dataChannelState=${dataChannelState.value}');
    buffer.writeln('events=${events.length}');
    buffer.writeln('---');

    for (final event in events) {
      buffer.writeln(
          '[${event.timestamp.toIso8601String()}] ${event.stage} ${event.toJson()}');
    }

    return buffer.toString();
  }
}
