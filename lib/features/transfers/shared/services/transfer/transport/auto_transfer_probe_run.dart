part of 'auto_transfer_orchestrator.dart';

/// Probes started for one send: [fast] resolves once a high-priority route is
/// known (or every probe settled), [all] once every probe settled.
class _ProbeRun {
  _ProbeRun(this.nearbyId);

  final String? nearbyId;
  final completed = <TransportProbeResult>[];
  final fastCompleter = Completer<List<TransportProbeResult>>();
  final all = Completer<List<TransportProbeResult>>();

  Future<List<TransportProbeResult>> get fast => fastCompleter.future;
}

extension _AutoTransferProbeRun on AutoTransferOrchestrator {
  _ProbeRun _startProbes(
    List<TransferTransport> transports,
    AutoTransferTarget target,
    Duration probeTimeout,
  ) {
    final peer = target.nearbyPeer;
    final nearbyId = peer == null
        ? null
        : peer.publicKey == 'nearby-native'
            ? SmartTransferConnectionSubtype.nearbyNative
            : SmartTransferConnectionSubtype.nearbyCompat;
    final run = _ProbeRun(nearbyId);
    final waitForNearby = transports.any((t) => t.id == nearbyId);

    void recordCompletion(TransportProbeResult result) {
      final probes = run.completed..add(result);
      if (!run.fastCompleter.isCompleted &&
          (!waitForNearby || probes.any((p) => p.transportId == nearbyId)) &&
          probes
              .any((p) => p.available && p.score >= earlyExitScoreThreshold)) {
        run.fastCompleter.complete(List.of(probes));
      }
      if (probes.length == transports.length) {
        if (!run.fastCompleter.isCompleted) {
          run.fastCompleter.complete(List.of(probes));
        }
        if (!run.all.isCompleted) run.all.complete(List.of(probes));
      }
    }

    if (transports.isEmpty) {
      run.fastCompleter.complete([]);
      run.all.complete([]);
      return run;
    }
    for (final transport in transports) {
      safeTransferProbe(transport, target, probeTimeout).then(
        recordCompletion,
        onError: (Object error) {
          recordCompletion(TransportProbeResult.unavailable(
            transportId: transport.id,
            routeKind: 'unknown',
            connectionSubtype: 'unknown',
            failureReason: TransportFailureReason.failed,
            detail: error.toString(),
          ));
        },
      );
    }
    return run;
  }
}
