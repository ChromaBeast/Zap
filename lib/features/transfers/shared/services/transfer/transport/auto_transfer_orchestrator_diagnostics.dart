part of 'auto_transfer_orchestrator.dart';

extension _AutoTransferOrchestratorDiagnostics on AutoTransferOrchestrator {
  void _recordDecision({
    required AutoTransferTarget target,
    required String targetKey,
    required String? networkHint,
    required String? selectedTransportId,
    required List<TransportProbeResult> probes,
    required Map<String, double> scoreAdjustments,
  }) {
    final diagnostics = AutoTransferDecisionDiagnostics(
      recordedAt: DateTime.now(),
      targetKind: target.kind,
      targetToken: _targetToken(targetKey),
      networkHint: networkHint,
      selectedTransportId: selectedTransportId,
      candidates: probes.map((probe) {
        final qualityAdjustment = scoreAdjustments[probe.transportId] ?? 0;
        return AutoTransferCandidateDiagnostics(
          transportId: probe.transportId,
          routeKind: probe.routeKind,
          connectionSubtype: probe.connectionSubtype,
          available: probe.available,
          baseScore: probe.score,
          qualityAdjustment: qualityAdjustment,
          finalScore: _score(probe, qualityAdjustment),
          failureReason: probe.failureReason,
          detail: probe.detail,
        );
      }).toList(growable: false)
        ..sort((a, b) => b.finalScore.compareTo(a.finalScore)),
    );
    _lastDecision = diagnostics;
    _onDecisionRecorded?.call(diagnostics);
  }

  String _targetToken(String targetKey) {
    final hash = targetKey.hashCode.abs().toRadixString(16).padLeft(8, '0');
    final token = hash.length > 8 ? hash.substring(0, 8) : hash;
    return 'target-$token';
  }
}
