part of 'auto_transfer_orchestrator_test.dart';

class _PreparedTransport extends TransferTransport {
  _PreparedTransport(this.id, this.score);
  @override
  final String id;
  final double score;
  final ready = Completer<_PreparedRoute?>();
  _PreparedRoute? route;
  int sendCalls = 0;
  @override
  bool get supportsPreparation => true;
  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async =>
      TransportProbeResult.available(
        transportId: id, routeKind: id, connectionSubtype: id, score: score,
      );
  @override
  Future<PreparedTransferRoute?> prepare(AutoTransferJob job,
      {TransportProbeResult? probeResult}) async {
    route = await ready.future;
    return route;
  }
  @override
  Future<TransferExecutionResult> send(AutoTransferJob job,
      {TransportProbeResult? probeResult}) async {
    sendCalls++;
    throw StateError('A prepared race must commit only its winner.');
  }
}

class _PreparedRoute extends PreparedTransferRoute {
  _PreparedRoute(this.transportId);
  @override
  final String transportId;
  int commits = 0;
  @override
  Future<TransferExecutionResult> commit() async {
    commits++;
    return TransferExecutionResult(
      transportId: transportId, started: true,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: transportId, localLane: true,
    );
  }
  @override
  Future<void> dispose() async {}
}
