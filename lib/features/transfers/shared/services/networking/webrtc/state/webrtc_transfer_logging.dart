part of '../webrtc_manager.dart';

/// Stages that fire many times per connection or per transfer: every ICE
/// candidate in both directions, every control frame, and the periodic progress
/// records. They stay in the in-memory ring and in telemetry — `buildDebugReport`
/// and the shareable transfer log are built from those — but in release builds
/// they skip [Zap.log], whose Crashlytics breadcrumb is a platform-channel hop
/// on the root isolate. Dozens of those during ICE gathering compete with the
/// connection they are describing.
const Set<String> _highFrequencyTransferStages = {
  'local_candidate_generated',
  'candidate_received',
  'candidate_added',
  'candidate_ignored',
  'candidate_queued',
  'data_channel_message_text',
  'data_channel_message_ignored_cancelled',
  'send_progress',
  'receive_progress',
  'receive_chunk_buffered_pre_metadata',
};

extension WebRTCTransferLogging on WebRTCManager {
  void _logTransferState(String stage,
      {String? transferId, Map<String, dynamic>? data}) {
    final rawTransferId =
        transferId ?? _incomingTransferId ?? _activeTransferSessionId;
    final payload = {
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
    };
    final effectiveTransferId =
        TransferDiagnosticsPolicy.publicId(rawTransferId);
    final sanitizedPayload = TransferDiagnosticsPolicy.sanitizePayload(
      payload,
      transferId: rawTransferId,
    );
    final debugPayload =
        kDebugMode ? Map<String, dynamic>.from(payload) : sanitizedPayload;
    final event = WebRTCDebugEvent(
      stage: stage,
      timestamp: DateTime.now(),
      transferId: kDebugMode
          ? rawTransferId
          : (effectiveTransferId.isEmpty ? null : effectiveTransferId),
      data: debugPayload,
    );
    _debugEvents.add(event);
    if (_debugEvents.length > 250) {
      _debugEvents.removeAt(0);
    }

    // Serialized once and shared by both sinks below; it used to be rebuilt for
    // each of them.
    final line = 'TransferState: ${event.toJson()}';
    if (kDebugMode || !_highFrequencyTransferStages.contains(stage)) {
      Zap.log(line);
    }
    if (Zap.isRegistered<TransferLogFileService>()) {
      final logFile = Zap.find<TransferLogFileService>();
      logFile.appendLine(line);
      final pretty =
          _buildPrettySessionLine(stage, effectiveTransferId, sanitizedPayload);
      if (pretty != null) {
        logFile.appendLine(pretty);
      }
    }

    if (rawTransferId != null && Zap.isRegistered<TransferTelemetryService>()) {
      final telemetry = Zap.find<TransferTelemetryService>();
      telemetry.event(
        rawTransferId,
        'webrtc_$stage',
        data: sanitizedPayload,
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

  bool _eventHasRelayCandidate(WebRTCDebugEvent event) {
    final rawType = event.data['candidateType']?.toString().toLowerCase();
    if (rawType == 'relay') return true;

    final turn = event.data['turnDiagnostics']?.toString().toLowerCase() ?? '';
    return turn.contains('localtype=relay') ||
        turn.contains('remotetype=relay');
  }

  String _buildCandidateSummary(List<WebRTCDebugEvent> events) {
    final localRelaySeen = events.any((event) =>
        event.stage == 'local_candidate_generated' &&
        _eventHasRelayCandidate(event));
    final remoteRelaySeen = events.any((event) =>
        event.stage == 'candidate_received' && _eventHasRelayCandidate(event));
    final remoteRelayAdded = events.any((event) =>
        event.stage == 'candidate_added' && _eventHasRelayCandidate(event));
    final selectedRelayPair = events.any((event) =>
        event.stage == 'selected_candidate_pair' &&
        _eventHasRelayCandidate(event));

    return [
      'localRelayCandidate=${localRelaySeen ? 'yes' : 'no'}',
      'remoteRelayCandidate=${remoteRelaySeen ? 'yes' : 'no'}',
      'remoteRelayAdded=${remoteRelayAdded ? 'yes' : 'no'}',
      'selectedRelayPair=${selectedRelayPair ? 'yes' : 'no'}',
      'dataChannelOpened=${_didDataChannelOpen(events) ? 'yes' : 'no'}',
    ].join(' | ');
  }

  bool _didDataChannelOpen(List<WebRTCDebugEvent> events) {
    return events.any((event) =>
        event.stage == 'wait_open_completed' ||
        (event.stage == 'data_channel_state_changed' &&
            event.data['state']?.toString().contains('Open') == true));
  }

  String _buildSelectedPairSummary(List<WebRTCDebugEvent> events) {
    WebRTCDebugEvent? event;
    for (final item in events.reversed) {
      if (item.stage == 'selected_candidate_pair') {
        event = item;
        break;
      }
    }
    if (event == null) return 'none';

    final localType = event.data['localCandidateType'] ?? '-';
    final localAddr = event.data['localAddress'] ?? '-';
    final remoteType = event.data['remoteCandidateType'] ?? '-';
    final remoteAddr = event.data['remoteAddress'] ?? '-';
    final route = event.data['route'] ?? currentConnectionRoute.label;

    return [
      'route=$route',
      'local=$localType@$localAddr',
      'remote=$remoteType@$remoteAddr',
    ].join(' | ');
  }

  String buildDebugReport({String? transferId}) {
    final publicTransferId = TransferDiagnosticsPolicy.publicId(transferId);
    final filtered = transferId == null
        ? _debugEvents
        : _debugEvents
            .where((event) => event.transferId == publicTransferId)
            .toList();
    final events = filtered.isNotEmpty
        ? filtered
        : _debugEvents.length <= 40
            ? List<WebRTCDebugEvent>.from(_debugEvents)
            : _debugEvents.sublist(_debugEvents.length - 40);

    final buffer = StringBuffer()
      ..writeln('Zap WebRTC Debug Report')
      ..writeln('generatedAt=${DateTime.now().toIso8601String()}');

    if (publicTransferId.isNotEmpty) {
      buffer.writeln('transferId=$publicTransferId');
    }
    if (_activeTransferSessionId != null) {
      buffer.writeln(
        'sessionId=${TransferDiagnosticsPolicy.publicId(_activeTransferSessionId)}',
      );
    }
    buffer.writeln('route=${currentConnectionRoute.label}');
    buffer.writeln('candidateSummary=${_buildCandidateSummary(events)}');
    buffer.writeln('selectedPair=${_buildSelectedPairSummary(events)}');
    if (TransferDiagnosticsPolicy.verboseLogging &&
        turnDiagnostics.value.isNotEmpty) {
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
