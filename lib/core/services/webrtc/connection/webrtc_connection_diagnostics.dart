part of '../webrtc_manager.dart';

extension WebRTCConnectionDiagnostics on WebRTCManager {
  Future<void> _logSelectedCandidatePair({required String trigger}) async {
    if (_peerConnection == null) return;

    try {
      final reports = await _peerConnection!.getStats();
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
        if (_lastSelectedIcePairLogKey != noPairKey) {
          _lastSelectedIcePairLogKey = noPairKey;
          _logTransferState('selected_candidate_pair_unavailable', data: {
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
      activeConnectionRoute.value = route;
      final relaySummary = _buildTurnDiagnosticsSummary(
        route: route,
        localCandidateType: localCandidateType,
        remoteCandidateType: remoteCandidateType,
        localAddress: localAddress,
        remoteAddress: remoteAddress,
      );
      if (relaySummary.isNotEmpty) {
        turnDiagnostics.value = relaySummary;
      }

      final signature = [
        trigger,
        selectedPair.id,
        localCandidate?.id ?? 'none',
        remoteCandidate?.id ?? 'none',
        _readStatValue(selectedPair.values, const ['state']) ?? 'unknown',
      ].join('|');
      if (_lastSelectedIcePairLogKey == signature) return;
      _lastSelectedIcePairLogKey = signature;

      _logTransferState('selected_candidate_pair', data: {
        'trigger': trigger,
        'pairId': selectedPair.id,
        'pairState': _readStatValue(selectedPair.values, const ['state']),
        'selected':
            _readStatValue(selectedPair.values, const ['selected']) ?? 'false',
        'nominated':
            _readStatValue(selectedPair.values, const ['nominated']) ?? 'false',
        'writable':
            _readStatValue(selectedPair.values, const ['writable']) ?? 'false',
        'bytesSent':
            _readStatValue(selectedPair.values, const ['bytesSent']) ?? '0',
        'bytesReceived':
            _readStatValue(selectedPair.values, const ['bytesReceived']) ?? '0',
        'route': route.label,
        'localCandidateType': localCandidateType,
        'localProtocol': localCandidate == null
            ? null
            : _readStatValue(localCandidate.values, const ['protocol']),
        'localAddress': localAddress,
        'localPort': localCandidate == null
            ? null
            : _readStatValue(localCandidate.values, const ['port']),
        'remoteCandidateType': remoteCandidateType,
        'remoteProtocol': remoteCandidate == null
            ? null
            : _readStatValue(remoteCandidate.values, const ['protocol']),
        'remoteAddress': remoteAddress,
        'remotePort': remoteCandidate == null
            ? null
            : _readStatValue(remoteCandidate.values, const ['port']),
      });
    } catch (e) {
      _logTransferState('selected_candidate_pair_log_failed', data: {
        'trigger': trigger,
        'error': e.toString(),
      });
    }
  }
}
