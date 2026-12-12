import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/device_model.dart';

part 'auto_transfer_orchestrator_prepared_fakes.dart';

void main() {
  registerNearbyPreparedRaceTest();
  group('AutoTransferOrchestrator', () {
    test('device race commits one prepared route and never sends twice',
        () async {
      final lan =
          _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
      final remote =
          _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
      lan.ready.complete(_PreparedRoute(lan.id));
      final result = await AutoTransferOrchestrator(
        transports: [lan, remote],
      ).send(AutoTransferJob(
        target: AutoTransferTarget.device(
            DeviceModel(
              id: 'device',
              name: 'Laptop',
              os: 'windows',
              lastSeen: DateTime.now(),
              isOnline: true,
            ),
            ownerUid: 'owner'),
        files: [ShareableFile(name: 'x', size: 1, path: '/tmp/x')],
      ));
      expect(result.execution.transportId, lan.id);
      expect(lan.sendCalls + remote.sendCalls, 0);
      expect(lan.route!.commits, 1);
      expect(remote.route?.commits ?? 0, 0);
    });

    test('prepared route falls back to ranked alternative when commit fails',
        () async {
      final lan =
          _PreparedTransport(SmartTransferConnectionSubtype.lanSocket, 100);
      final remote =
          _PreparedTransport(SmartTransferConnectionSubtype.webrtcDirect, 25);
      final fallback = _FakeTransport(id: 'fallback_ranked', score: 10);
      lan.ready.complete(_PreparedRoute(lan.id, failCommit: true));
      final result = await AutoTransferOrchestrator(
        transports: [lan, remote, fallback],
      ).send(AutoTransferJob(
        target: AutoTransferTarget.device(
            DeviceModel(
              id: 'device',
              name: 'Laptop',
              os: 'windows',
              lastSeen: DateTime.now(),
              isOnline: true,
            ),
            ownerUid: 'owner'),
        files: [ShareableFile(name: 'x', size: 1, path: '/tmp/x')],
      ));
      expect(result.execution.transportId, 'fallback_ranked');
      expect(fallback.sendCalls, 1);
    });
    test('uses the highest scoring available transport', () async {
      final slow = _FakeTransport(id: 'slow', score: 30);
      final fast = _FakeTransport(id: 'fast', score: 80);
      final orchestrator = AutoTransferOrchestrator(
        transports: [slow, fast],
      );

      final result = await orchestrator.send(_sampleJob());

      expect(result.execution.transportId, 'fast');
      expect(fast.sendCalls, 1);
      expect(slow.sendCalls, 0);
    });

    test('falls back when a better route cannot start', () async {
      final first = _FakeTransport(
        id: 'first',
        score: 70,
        sendStarted: false,
      );
      final fallback = _FakeTransport(id: 'fallback', score: 40);
      final orchestrator = AutoTransferOrchestrator(
        transports: [first, fallback],
      );

      final result = await orchestrator.send(_sampleJob());

      expect(result.execution.transportId, 'fallback');
      expect(first.sendCalls, 1);
      expect(fallback.sendCalls, 1);
    });

    test(
        'falls back to slower probe when high-priority early-exit route cannot start',
        () async {
      final highPriority = _FakeTransport(
        id: 'lan',
        score: 100,
        sendStarted: false,
      );
      final remoteFallback = _FakeTransport(id: 'remote', score: 25);
      final orchestrator = AutoTransferOrchestrator(
        transports: [highPriority, remoteFallback],
      );

      final result = await orchestrator.send(_sampleJob());

      expect(result.execution.transportId, 'remote');
      expect(highPriority.sendCalls, 1);
      expect(remoteFallback.sendCalls, 1);
    });

    test('ignores unavailable transports', () async {
      final unavailable = _FakeTransport(
        id: 'unavailable',
        score: 100,
        available: false,
      );
      final fallback = _FakeTransport(id: 'fallback', score: 10);
      final orchestrator = AutoTransferOrchestrator(
        transports: [unavailable, fallback],
      );

      final result = await orchestrator.send(_sampleJob());

      expect(result.execution.transportId, 'fallback');
      expect(unavailable.sendCalls, 0);
      expect(fallback.sendCalls, 1);
    });

    test('uses route quality to avoid a recently failed route', () async {
      final unstable = _FakeTransport(
        id: 'unstable',
        score: 50,
        sendStarted: false,
      );
      final steady = _FakeTransport(id: 'steady', score: 45);
      final orchestrator = AutoTransferOrchestrator(
        transports: [unstable, steady],
        networkHintProvider: () => 'wifi-a',
      );

      final first = await orchestrator.send(_sampleJob());
      unstable.sendStarted = true;
      steady.sendCalls = 0;
      unstable.sendCalls = 0;
      final second = await orchestrator.send(_sampleJob());

      expect(first.execution.transportId, 'steady');
      expect(second.execution.transportId, 'steady');
      expect(steady.sendCalls, 1);
      expect(unstable.sendCalls, 0);
    });

    test('publishes decision diagnostics and route quality entries', () async {
      final first = _FakeTransport(id: 'first', score: 55);
      final second = _FakeTransport(id: 'second', score: 50);
      final orchestrator = AutoTransferOrchestrator(
        transports: [first, second],
        networkHintProvider: () => 'wifi-a',
      );

      final result = await orchestrator.send(_sampleJob());

      final diagnostics = result.diagnostics;
      final entries = orchestrator.routeQualityEntries();

      expect(diagnostics, isNotNull);
      expect(diagnostics!.selectedTransportId, 'first');
      expect(diagnostics.candidates, isNotEmpty);
      expect(diagnostics.candidates.first.transportId, 'first');
      expect(entries, isNotEmpty);
      expect(entries.first.transportId, 'first');
      expect(entries.first.successCount, 1);
    });
    test('recovers from synchronous probe exception without stalling',
        () async {
      final crashing = _CrashingProbeTransport(id: 'crashing', score: 90);
      final fallback = _FakeTransport(id: 'fallback', score: 50);
      final orchestrator = AutoTransferOrchestrator(
        transports: [crashing, fallback],
      );

      final result = await orchestrator.send(_sampleJob());

      expect(result.execution.transportId, 'fallback');
      expect(fallback.sendCalls, 1);
    });
  });
}

class _FakeTransport extends TransferTransport {
  _FakeTransport({
    required this.id,
    required this.score,
    this.available = true,
    this.sendStarted = true,
  });

  @override
  final String id;

  final double score;
  final bool available;
  bool sendStarted;
  int sendCalls = 0;

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    if (!available) {
      return TransportProbeResult.unavailable(
        transportId: id,
        routeKind: SmartTransferRouteKind.nearby,
        connectionSubtype: id,
      );
    }
    return TransportProbeResult.available(
      transportId: id,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: id,
      score: score,
    );
  }

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    sendCalls += 1;
    return TransferExecutionResult(
      transportId: id,
      started: sendStarted,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: id,
      localLane: true,
    );
  }
}

AutoTransferJob _sampleJob() {
  return AutoTransferJob(
    target: AutoTransferTarget.nearbyPeer(
      LocalNearbyPeer(
        uid: 'friend',
        displayName: 'Friend',
        deviceId: 'device',
        publicKey: 'nearby',
        expiresAt: DateTime.now().add(const Duration(minutes: 1)),
        address: '127.0.0.1',
        port: 4040,
        visibility: 'friends',
      ),
    ),
    files: [
      ShareableFile(
        name: 'hello.txt',
        size: 5,
        path: '/tmp/hello.txt',
      ),
    ],
  );
}

class _CrashingProbeTransport extends TransferTransport {
  _CrashingProbeTransport({required this.id, required this.score});

  @override
  final String id;
  final double score;

  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) {
    throw StateError('Synchronous crash in probe');
  }

  @override
  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async {
    return TransferExecutionResult(
      transportId: id,
      started: false,
      routeKind: SmartTransferRouteKind.nearby,
      connectionSubtype: id,
      localLane: true,
    );
  }
}
