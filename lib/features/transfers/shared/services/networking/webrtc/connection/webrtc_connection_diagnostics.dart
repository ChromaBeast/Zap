part of '../webrtc_manager.dart';

/// The fields read from one ICE candidate's stats report.
typedef _CandidateStats = ({
  String? id,
  String? type,
  String? address,
  String? protocol,
  String? port,
});

extension WebRTCConnectionDiagnostics on WebRTCManager {
  _CandidateStats _candidateStats(StatsReport? report) {
    if (report == null) {
      return (id: null, type: null, address: null, protocol: null, port: null);
    }
    final values = report.values;
    return (
      id: report.id,
      type: _readStatValue(values, [
        'candidateType',
        'candidateType'.toLowerCase(),
        'type',
      ]),
      address: _readStatValue(values, const ['address', 'ip']),
      protocol: _readStatValue(values, const ['protocol']),
      port: _readStatValue(values, const ['port']),
    );
  }

  /// The transport's selected candidate pair, else the first selected (or
  /// nominated and succeeded) pair; null when there is none.
  StatsReport? _findSelectedCandidatePair(
    List<StatsReport> reports,
    Map<String, StatsReport> byId,
  ) {
    for (final report in reports) {
      final type = report.type.toLowerCase();
      if (!type.contains('transport')) continue;
      final selectedPairId = _readStatValue(report.values, const [
        'selectedCandidatePairId',
        'selectedcandidatepairid',
      ]);
      if (selectedPairId != null && byId.containsKey(selectedPairId)) {
        return byId[selectedPairId];
      }
    }

    for (final report in reports) {
      final type = report.type.toLowerCase();
      if (!type.contains('candidate-pair') && !type.contains('candidatepair')) {
        continue;
      }
      final selected = _readBoolStat(report.values, const ['selected']);
      final nominated = _readBoolStat(report.values, const ['nominated']);
      final state =
          _readStatValue(report.values, const ['state'])?.toLowerCase();
      if (selected || (nominated && state == 'succeeded')) return report;
    }
    return null;
  }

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
      final selectedPair = _findSelectedCandidatePair(reports, byId);
      if (selectedPair == null || selectedPair.id.isEmpty) {
        final noPairKey = '$trigger|unavailable';
        if (session.lastSelectedIcePairLogKey != noPairKey) {
          session.lastSelectedIcePairLogKey = noPairKey;
          _logTransferState('selected_candidate_pair_unavailable',
              transferId: sessionId, data: {'trigger': trigger});
        }
        return;
      }

      final local = _candidateStats(byId[_readStatValue(selectedPair.values,
          const ['localCandidateId', 'localcandidateid'])]);
      final remote = _candidateStats(byId[_readStatValue(selectedPair.values,
          const ['remoteCandidateId', 'remotecandidateid'])]);
      final route = _recordSelectedRoute(session, sessionId, local, remote);

      final pairState = _readStatValue(selectedPair.values, const ['state']);
      final signature = [
        trigger,
        selectedPair.id,
        local.id ?? 'none',
        remote.id ?? 'none',
        pairState ?? 'unknown',
      ].join('|');
      if (session.lastSelectedIcePairLogKey == signature) return;
      session.lastSelectedIcePairLogKey = signature;

      String pairStat(String key, String fallback) =>
          _readStatValue(selectedPair.values, [key]) ?? fallback;
      _logTransferState('selected_candidate_pair',
          transferId: sessionId,
          data: {
            'trigger': trigger,
            'pairId': selectedPair.id,
            'pairState': pairState,
            'selected': pairStat('selected', 'false'),
            'nominated': pairStat('nominated', 'false'),
            'writable': pairStat('writable', 'false'),
            'bytesSent': pairStat('bytesSent', '0'),
            'bytesReceived': pairStat('bytesReceived', '0'),
            'route': route.label,
            'localCandidateType': local.type,
            'localProtocol': local.protocol,
            'localAddress': local.address,
            'localPort': local.port,
            'remoteCandidateType': remote.type,
            'remoteProtocol': remote.protocol,
            'remoteAddress': remote.address,
            'remotePort': remote.port,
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

  /// Classifies the selected pair's route and stores it, with any TURN
  /// diagnostics, on [session]; refreshes the observables when it is current.
  WebRTCConnectionRoute _recordSelectedRoute(
    WebRTCTransferSession session,
    String sessionId,
    _CandidateStats local,
    _CandidateStats remote,
  ) {
    final route = _classifyConnectionRoute(
      localCandidateType: local.type,
      remoteCandidateType: remote.type,
      localAddress: local.address,
      remoteAddress: remote.address,
    );
    if (route == WebRTCConnectionRoute.relayed) {
      _rememberPreferredTurnTransport(local.protocol ?? remote.protocol);
    }
    session.activeConnectionRoute = route;
    final relaySummary = _buildTurnDiagnosticsSummary(
      route: route,
      localCandidateType: local.type,
      remoteCandidateType: remote.type,
      localAddress: local.address,
      remoteAddress: remote.address,
    );
    if (relaySummary.isNotEmpty) {
      session.turnDiagnostics = relaySummary;
    }
    if (_activeTransferSessionId == sessionId ||
        _sessionStore.currentSessionKey == sessionId) {
      _syncConnectionObservablesFrom(session);
    }
    return route;
  }
}
