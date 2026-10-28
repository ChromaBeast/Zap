import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

class _Transport extends TransferTransport {
  _Transport(this.id, this.score, {this.terminal = false, this.calls});

  @override
  final String id;
  final double score;
  final bool terminal;
  final List<String>? calls;
  int sendCalls = 0;

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async =>
      TransportProbeResult.available(
        transportId: id,
        routeKind: SmartTransferRouteKind.nearby,
        connectionSubtype: id,
        score: score,
      );

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    sendCalls++;
    calls?.add(id);
    return TransferExecutionResult(
      transportId: id,
      started: !terminal,
      terminalFailure: terminal,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: id,
      localLane: true,
    );
  }
}

AutoTransferJob _job({
  required String publicKey,
  TransferSendMode mode = TransferSendMode.auto,
}) =>
    AutoTransferJob(
      target: AutoTransferTarget.nearbyPeer(LocalNearbyPeer(
        uid: 'friend',
        displayName: 'Friend',
        deviceId: 'device',
        publicKey: publicKey,
        expiresAt: DateTime.now().add(const Duration(minutes: 1)),
        address: '127.0.0.1',
        port: 4040,
        visibility: 'friends',
      )),
      files: [ShareableFile(name: 'a.txt', size: 1, path: '/tmp/a.txt')],
      mode: mode,
    );

/// A route that is ready at once and fails its commit after starting.
class _TerminalPrepared extends _Transport {
  _TerminalPrepared(super.id, super.score);
  @override
  bool get supportsPreparation => true;
  @override
  Future<PreparedTransferRoute?> prepare(AutoTransferJob job,
          {TransportProbeResult? probeResult}) async =>
      _TerminalRoute(id);
}

class _TerminalRoute extends PreparedTransferRoute {
  _TerminalRoute(this.transportId);
  @override
  final String transportId;
  @override
  Future<TransferExecutionResult> commit() async => TransferExecutionResult(
        transportId: transportId,
        started: false,
        terminalFailure: true,
        routeKind: SmartTransferRouteKind.lan,
        connectionSubtype: transportId,
        localLane: true,
      );
  @override
  Future<void> dispose() async {}
}

/// Remote route that never becomes ready, so the LAN preparation wins.
class _SlowPrepared extends _Transport {
  _SlowPrepared(super.id, super.score);
  @override
  bool get supportsPreparation => true;
  @override
  Future<PreparedTransferRoute?> prepare(AutoTransferJob job,
          {TransportProbeResult? probeResult}) =>
      Completer<PreparedTransferRoute?>().future;
}

AutoTransferJob _deviceJob() => AutoTransferJob(
      target: AutoTransferTarget.device(
        DeviceModel(
          id: 'laptop',
          name: 'Laptop',
          os: 'macos',
          lastSeen: DateTime.now(),
          isOnline: true,
        ),
        ownerUid: 'owner',
      ),
      files: [ShareableFile(name: 'a.txt', size: 1, path: '/tmp/a.txt')],
    );

void main() {
  test('Local mode can send to a Nearby Native peer', () async {
    final native = _Transport(SmartTransferConnectionSubtype.nearbyNative, 82);
    final result = await AutoTransferOrchestrator(transports: [native]).send(
      _job(publicKey: 'nearby-native', mode: TransferSendMode.local),
    );
    expect(result.execution.transportId, native.id);
    expect(native.sendCalls, 1);
  });

  test('a terminal failure counts against the route, not for it', () async {
    final cache = TransferRouteQualityCache();
    final lan = _Transport(
      SmartTransferConnectionSubtype.nearbyCompat,
      72,
      terminal: true,
    );
    final job = _job(publicKey: 'nearby');
    final result = await AutoTransferOrchestrator(
      transports: [lan],
      routeQualityCache: cache,
    ).send(job);
    expect(result.execution.terminalFailure, isTrue);
    expect(
      cache.scoreAdjustment(
        targetKey: job.target.cacheKey(networkHint: null),
        transportId: lan.id,
      ),
      lessThan(0),
    );
  });

  test('secure friend LAN is tried before the generic nearby route', () async {
    final calls = <String>[];
    final compat = _Transport(
      SmartTransferConnectionSubtype.nearbyCompat,
      72,
      calls: calls,
    );
    final friendLan = _Transport('friend_lan_secure', 96, calls: calls);
    final result = await AutoTransferOrchestrator(
      transports: [compat, friendLan],
    ).send(_job(publicKey: 'nearby'));
    expect(result.execution.transportId, friendLan.id);
    expect(calls, [friendLan.id]);
  });

  test('LAN result timeout grows with file size', () {
    const gib = 1024 * 1024 * 1024;
    expect(LanDirectTransportService.resultTimeoutFor(0),
        const Duration(minutes: 5));
    expect(LanDirectTransportService.resultTimeoutFor(20 * gib),
        greaterThan(const Duration(minutes: 20)));
  });

  test('a prepared LAN route failing after it started never goes remote',
      () async {
    final lan =
        _TerminalPrepared(SmartTransferConnectionSubtype.lanSocket, 100);
    final remote =
        _SlowPrepared(SmartTransferConnectionSubtype.webrtcDirect, 25);

    final result =
        await AutoTransferOrchestrator(transports: [lan, remote]).send(
      _deviceJob(),
    );

    expect(result.execution.terminalFailure, isTrue);
    expect(remote.sendCalls, 0);
  });

  test('Local mode with no reachable route explains how to fix it', () async {
    await expectLater(
      AutoTransferOrchestrator(transports: const []).send(
        _job(publicKey: 'nearby', mode: TransferSendMode.local),
      ),
      throwsA(isA<StateError>().having(
          (e) => e.message, 'message', contains('same Wi-Fi or hotspot'))),
    );
  });
}
