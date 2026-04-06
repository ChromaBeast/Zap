part of '../webrtc_manager.dart';

extension WebRTCConnectionDiagnostics on WebRTCManager {
  Future<void> _logSelectedCandidatePair({
    required String trigger,
    String? transferSessionId,
  }) async {
    final sessionId = transferSessionId ?? _activeTransferSessionId;
    if (sessionId == null) return;
    final session = _sessionStore.sessionFor(sessionId);
    if (session == null) return;
    final peerConnection = session.peerConnection;
    if (peerConnection == null) return;

    try {
      final reports = await peerConnection.getStats();
      if (reports.isEmpty) return;

      final byId = <String, StatsReport>{
        for (final report in reports) report.id: report,
      };

      StatsReport? selectedPair;

      for (final report in reports) {
        final type = report.type.toLowerCase();
        if (!type.contains('transport')) continue;
        final selectedPairId = _readStatValue(report.values, const [
          'selectedCandidatePairId',
          'selectedcandidatepairid',
        ]);
        if (selectedPairId != null && byId.containsKey(selectedPairId)) {
          selectedPair = byId[selectedPairId];
          break;
        }
      }

      selectedPair ??= reports.firstWhere(
        (report) {
          final type = report.type.toLowerCase();
          if (!type.contains('candidate-pair') &&
              !type.contains('candidatepair')) {
            return false;
          }
          final selected = _readBoolStat(report.values, const ['selected']);
          final nominated = _readBoolStat(report.values, const ['nominated']);
          final state =
              _readStatValue(report.values, const ['state'])?.toLowerCase();
          return selected || (nominated && state == 'succeeded');
        },
        orElse: () => StatsReport('', '', 0, const {}),
      );

      if (selectedPair.id.isEmpty) {
        final noPairKey = '$trigger|unavailable';
        if (session.lastSelectedIcePairLogKey != noPairKey) {
          session.lastSelectedIcePairLogKey = noPairKey;
          _logTransferState('selected_candidate_pair_unavailable',
              transferId: sessionId,
              data: {
                'trigger': trigger,
              });
        }
        return;
      }

      final localCandidateId = _readStatValue(selectedPair.values, const [
        'localCandidateId',
        'localcandidateid',
      ]);
      final remoteCandidateId = _readStatValue(selectedPair.values, const [
        'remoteCandidateId',
        'remotecandidateid',
      ]);

      final localCandidate =
          localCandidateId == null ? null : byId[localCandidateId];
      final remoteCandidate =
          remoteCandidateId == null ? null : byId[remoteCandidateId];
      final localCandidateType = localCandidate == null
          ? null
          : _readStatValue(localCandidate.values, [
              'candidateType',
              'candidateType'.toLowerCase(),
              'type',
            ]);
      final remoteCandidateType = remoteCandidate == null
          ? null
          : _readStatValue(remoteCandidate.values, [
              'candidateType',
              'candidateType'.toLowerCase(),
              'type',
            ]);
      final localAddress = localCandidate == null
          ? null
          : _readStatValue(localCandidate.values, const ['address', 'ip']);
      final remoteAddress = remoteCandidate == null
          ? null
          : _readStatValue(remoteCandidate.values, const ['address', 'ip']);
      final route = _classifyConnectionRoute(
        localCandidateType: localCandidateType,
        remoteCandidateType: remoteCandidateType,
        localAddress: localAddress,
        remoteAddress: remoteAddress,
      );
      final localProtocol = localCandidate == null
          ? null
          : _readStatValue(localCandidate.values, const ['protocol']);
      final remoteProtocol = remoteCandidate == null
          ? null
          : _readStatValue(remoteCandidate.values, const ['protocol']);
      if (route == WebRTCConnectionRoute.relayed) {
        _rememberPreferredTurnTransport(localProtocol ?? remoteProtocol);
      }
      session.activeConnectionRoute = route;
      final relaySummary = _buildTurnDiagnosticsSummary(
        route: route,
        localCandidateType: localCandidateType,
        remoteCandidateType: remoteCandidateType,
        localAddress: localAddress,
        remoteAddress: remoteAddress,
      );
      if (relaySummary.isNotEmpty) {
        session.turnDiagnostics = relaySummary;
      }
      if (_activeTransferSessionId == sessionId ||
          _sessionStore.currentSessionKey == sessionId) {
        _syncConnectionObservablesFrom(session);
      }

      final signature = [
        trigger,
        selectedPair.id,
        localCandidate?.id ?? 'none',
        remoteCandidate?.id ?? 'none',
        _readStatValue(selectedPair.values, const ['state']) ?? 'unknown',
      ].join('|');
      if (session.lastSelectedIcePairLogKey == signature) return;
      session.lastSelectedIcePairLogKey = signature;

      _logTransferState('selected_candidate_pair',
          transferId: sessionId,
          data: {
            'trigger': trigger,
            'pairId': selectedPair.id,
            'pairState': _readStatValue(selectedPair.values, const ['state']),
            'selected':
                _readStatValue(selectedPair.values, const ['selected']) ??
                    'false',
            'nominated':
                _readStatValue(selectedPair.values, const ['nominated']) ??
                    'false',
            'writable':
                _readStatValue(selectedPair.values, const ['writable']) ??
                    'false',
            'bytesSent':
                _readStatValue(selectedPair.values, const ['bytesSent']) ?? '0',
            'bytesReceived':
                _readStatValue(selectedPair.values, const ['bytesReceived']) ??
                    '0',
            'route': route.label,
            'localCandidateType': localCandidateType,
            'localProtocol': localProtocol,
            'localAddress': localAddress,
            'localPort': localCandidate == null
                ? null
                : _readStatValue(localCandidate.values, const ['port']),
            'remoteCandidateType': remoteCandidateType,
            'remoteProtocol': remoteProtocol,
            'remoteAddress': remoteAddress,
            'remotePort': remoteCandidate == null
                ? null
                : _readStatValue(remoteCandidate.values, const ['port']),
          });
    } catch (e) {
      _logTransferState('selected_candidate_pair_log_failed',
          transferId: sessionId,
          data: {
            'trigger': trigger,
            'error': e.toString(),
          });
    }
  }
}
