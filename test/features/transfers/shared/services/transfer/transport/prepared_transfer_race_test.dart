import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/prepared_transfer_race.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/shareable_file.dart';

void main() {
  test('LAN ready before the head start skips remote preparation', () async {
    final lan = _Transport('lan');
    final remote = _Transport('remote');
    lan.ready.complete(_Route('lan'));
    final route = await _race(lan, remote);
    expect(route?.transportId, 'lan');
    await Future<void>.delayed(const Duration(milliseconds: 25));
    expect(remote.prepareCalls, 0);
    expect(lan.sendCalls + remote.sendCalls, 0);
  });

  test('remote readiness wins and late LAN is disposed', () async {
    final lan = _Transport('lan');
    final remote = _Transport('remote');
    final lateLan = _Route('lan');
    final remoteRoute = _Route('remote');
    final future = _race(lan, remote);
    await Future<void>.delayed(const Duration(milliseconds: 15));
    remote.ready.complete(remoteRoute);
    expect(await future, same(remoteRoute));
    lan.ready.complete(lateLan);
    await Future<void>.delayed(Duration.zero);
    expect(lateLan.disposed, isTrue);
    await remoteRoute.commit();
    expect(remoteRoute.commits, 1);
    expect(lateLan.commits, 0);
  });

  test('LAN failure starts remote without waiting for the head start',
      () async {
    final lan = _Transport('lan');
    final remote = _Transport('remote');
    final future = _race(lan, remote, const Duration(seconds: 1));
    lan.ready.complete(null);
    await Future<void>.delayed(Duration.zero);
    expect(remote.prepareCalls, 1);
    remote.ready.complete(_Route('remote'));
    expect((await future)?.transportId, 'remote');
  });
}

Future<PreparedTransferRoute?> _race(
  _Transport lan,
  _Transport remote, [
  Duration headStart = const Duration(milliseconds: 10),
]) =>
    racePreparedDeviceRoutes(
      job: AutoTransferJob(
        target: AutoTransferTarget.nearbyPeer(LocalNearbyPeer(
          uid: 'u',
          displayName: 'peer',
          deviceId: 'd',
          publicKey: 'key',
          expiresAt: DateTime.now().add(const Duration(minutes: 1)),
          address: '127.0.0.1',
          port: 42,
          visibility: 'friends',
        )),
        files: [ShareableFile(name: 'x', size: 1, path: '/tmp/x')],
      ),
      lan: lan,
      lanProbe: lan._probe,
      remote: remote,
      remoteProbe: remote._probe,
      remoteHeadStart: headStart,
    );

class _Transport extends TransferTransport {
  _Transport(this.id);
  @override
  final String id;
  final ready = Completer<PreparedTransferRoute?>();
  int prepareCalls = 0;
  int sendCalls = 0;
  TransportProbeResult get _probe => TransportProbeResult.available(
        transportId: id,
        routeKind: id,
        connectionSubtype: id,
        score: 1,
      );
  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async => _probe;
  @override
  Future<PreparedTransferRoute?> prepare(AutoTransferJob job,
      {TransportProbeResult? probeResult}) {
    prepareCalls++;
    return ready.future;
  }

  @override
  Future<TransferExecutionResult> send(AutoTransferJob job,
      {TransportProbeResult? probeResult}) async {
    sendCalls++;
    throw StateError('Only the prepared winner may send.');
  }
}

class _Route extends PreparedTransferRoute {
  _Route(this.transportId);
  @override
  final String transportId;
  int commits = 0;
  bool disposed = false;
  @override
  Future<TransferExecutionResult> commit() async {
    commits++;
    return TransferExecutionResult(
      transportId: transportId,
      started: true,
      routeKind: transportId,
      connectionSubtype: transportId,
      localLane: transportId == 'lan',
    );
  }

  @override
  Future<void> dispose() async => disposed = true;
}
