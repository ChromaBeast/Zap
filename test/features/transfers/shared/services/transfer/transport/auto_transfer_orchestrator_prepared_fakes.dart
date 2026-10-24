part of 'auto_transfer_orchestrator_test.dart';

class _PreparedTransport extends TransferTransport {
  _PreparedTransport(this.id, this.score);
  @override
  final String id;
  final double score;
  final ready = Completer<_PreparedRoute?>();
  _PreparedRoute? route;
  int sendCalls = 0;
  int prepareCalls = 0;
  @override
  bool get supportsPreparation => true;
  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async =>
      TransportProbeResult.available(
        transportId: id,
        routeKind: id,
        connectionSubtype: id,
        score: score,
      );
  @override
  Future<PreparedTransferRoute?> prepare(AutoTransferJob job,
      {TransportProbeResult? probeResult}) async {
    prepareCalls++;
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
  _PreparedRoute(this.transportId, {this.failCommit = false});
  @override
  final String transportId;
  final bool failCommit;
  int commits = 0;
  int disposals = 0;
  @override
  Future<TransferExecutionResult> commit() async {
    commits++;
    if (failCommit) {
      throw StateError('Simulated commit failure');
    }
    return TransferExecutionResult(
      transportId: transportId,
      started: true,
      routeKind: SmartTransferRouteKind.lan,
      connectionSubtype: transportId,
      localLane: true,
    );
  }

  @override
  Future<void> dispose() async => disposals++;
}

void registerNearbyPreparedRaceTest() {
  for (final (nearbyId, score) in [
    (SmartTransferConnectionSubtype.nearbyNative, 82.0),
    (SmartTransferConnectionSubtype.nearbyCompat, 72.0),
  ]) {
    test('$nearbyId starts before internet when LAN readiness is slow',
        () async {
      final lan =
          _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
      final remote =
          _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
      final nearby = _DelayedNearbyTransport(id: nearbyId, score: score);
      final remoteRoute = _PreparedRoute(remote.id);
      remote.ready.complete(remoteRoute);
      final pending =
          AutoTransferOrchestrator(transports: [lan, nearby, remote])
              .send(_knownNearbyJob(nearbyId));
      final lateLan = _PreparedRoute(lan.id);
      final slowPreparation = Future<void>.delayed(
        const Duration(milliseconds: 600),
        () => lan.ready.complete(lateLan),
      );

      final result = await pending;

      expect(result.execution.transportId, nearbyId);
      expect(result.localLane, isTrue);
      expect(nearby.sendCalls, 1);
      expect(lan.prepareCalls, 1);
      expect(lan.sendCalls, 0);
      expect(remote.prepareCalls, 0);
      expect(remote.sendCalls, 0);
      expect(remoteRoute.commits, 0);
      expect(lateLan.commits, 0);
      await slowPreparation;
      await Future<void>.delayed(Duration.zero);
      expect(lateLan.disposals, 1);
    });

    test('$nearbyId terminal outcome prevents internet fallback', () async {
      final lan =
          _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
      final remote =
          _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
      final nearby = _DelayedNearbyTransport(
        id: nearbyId,
        score: score,
        terminalFailure: true,
      );
      final remoteRoute = _PreparedRoute(remote.id);
      lan.ready.complete(null);
      remote.ready.complete(remoteRoute);

      final result = await AutoTransferOrchestrator(
        transports: [lan, nearby, remote],
      ).send(_knownNearbyJob(nearbyId));

      expect(result.execution.transportId, nearbyId);
      expect(result.execution.terminalFailure, isTrue);
      expect(nearby.sendCalls, 1);
      expect(remote.prepareCalls, 0);
      expect(remote.sendCalls, 0);
      expect(remoteRoute.commits, 0);
    });

    test('$nearbyId preserves quick LAN readiness preference', () async {
      final lan =
          _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
      final remote =
          _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
      final nearby = _FakeTransport(id: nearbyId, score: score);
      final lanRoute = _PreparedRoute(lan.id);
      final remoteRoute = _PreparedRoute(remote.id);
      lan.ready.complete(lanRoute);
      remote.ready.complete(remoteRoute);

      final result = await AutoTransferOrchestrator(
        transports: [lan, nearby, remote],
      ).send(_knownNearbyJob(nearbyId));

      expect(result.execution.transportId, lan.id);
      expect(result.localLane, isTrue);
      expect(lanRoute.commits, 1);
      expect(nearby.sendCalls, 0);
      expect(remote.prepareCalls, 0);
      expect(remoteRoute.commits, 0);
    });

    test('$nearbyId allows internet after local routes cannot start', () async {
      final lan =
          _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
      final remote =
          _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
      final nearby =
          _FakeTransport(id: nearbyId, score: score, sendStarted: false);
      final remoteRoute = _PreparedRoute(remote.id);
      lan.ready.complete(null);
      remote.ready.complete(remoteRoute);

      final result = await AutoTransferOrchestrator(
        transports: [lan, nearby, remote],
      ).send(_knownNearbyJob(nearbyId));

      expect(result.execution.transportId, remote.id);
      expect(nearby.sendCalls, 1);
      expect(remoteRoute.commits, 1);
      expect(remote.sendCalls, 0);
    });
  }
  test('known nearby device races readiness without waiting for slow LAN',
      () async {
    final device = DeviceModel(
      id: 'device',
      name: 'Laptop',
      os: 'windows',
      lastSeen: DateTime.now(),
      isOnline: true,
    );
    final peer = LocalNearbyPeer(
      uid: 'owner',
      deviceId: device.id,
      displayName: device.name,
      publicKey: 'nearby-native',
      address: 'native',
      port: 0,
      expiresAt: DateTime(2100),
      visibility: 'own_device',
    );
    final lan =
        _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
    final remote =
        _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
    final remoteRoute = _PreparedRoute(remote.id);
    remote.ready.complete(remoteRoute);
    final result = await AutoTransferOrchestrator(transports: [lan, remote])
        .send(AutoTransferJob(
      target: AutoTransferTarget.nearbyPeer(peer, device: device),
      files: [ShareableFile(name: 'x', size: 1, path: '/tmp/x')],
    ));
    expect(result.execution.transportId, remote.id);
    expect(remoteRoute.commits, 1);
    expect(lan.sendCalls + remote.sendCalls, 0);
    final lateLan = _PreparedRoute(lan.id);
    lan.ready.complete(lateLan);
    await Future<void>.delayed(Duration.zero);
    expect(lateLan.commits, 0);
    expect(lateLan.disposals, 1);
  });
}

AutoTransferJob _knownNearbyJob(String nearbyId) {
  final device = DeviceModel(
    id: 'device',
    name: 'Laptop',
    os: 'windows',
    lastSeen: DateTime.now(),
    isOnline: true,
  );
  return AutoTransferJob(
    target: AutoTransferTarget.nearbyPeer(
      LocalNearbyPeer(
        uid: 'owner',
        deviceId: device.id,
        displayName: device.name,
        publicKey: nearbyId == SmartTransferConnectionSubtype.nearbyNative
            ? 'nearby-native'
            : 'nearby-compat-key',
        address: '127.0.0.1',
        port: 4040,
        expiresAt: DateTime(2100),
        visibility: 'own_device',
      ),
      device: device,
    ),
    files: [ShareableFile(name: 'x', size: 1, path: '/tmp/x')],
  );
}

class _DelayedNearbyTransport extends _FakeTransport {
  _DelayedNearbyTransport({
    required super.id,
    required super.score,
    this.terminalFailure = false,
  });
  final bool terminalFailure;

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    await Future<void>.delayed(const Duration(milliseconds: 30));
    return super.probe(target);
  }

  @override
  Future<TransferExecutionResult> send(AutoTransferJob job,
      {TransportProbeResult? probeResult}) async {
    sendCalls++;
    return TransferExecutionResult(
      transportId: id,
      started: !terminalFailure,
      terminalFailure: terminalFailure,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: id,
      localLane: true,
    );
  }
}
