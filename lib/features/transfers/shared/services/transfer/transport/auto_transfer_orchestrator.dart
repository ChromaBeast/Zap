import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/prepared_transfer_race.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_probe.dart';

class AutoTransferOrchestrator {
  AutoTransferOrchestrator({
    required List<TransferTransport> transports,
    TransferRouteQualityCache? routeQualityCache,
    String? Function()? networkHintProvider,
    void Function(AutoTransferDecisionDiagnostics diagnostics)?
        onDecisionRecorded,
    this.probeTimeout = const Duration(milliseconds: 1800),
    // Any transport whose probe score meets or exceeds this threshold is
    // considered high-priority. The first such available result short-circuits
    // the probe phase so we don't wait for slower transports to time out.
    // LAN = 100, Nearby Native = 82 qualify; Nearby Compat and Remote do not.
    this.earlyExitScoreThreshold = 80,
  })  : _transports = transports,
        _routeQualityCache = routeQualityCache ?? TransferRouteQualityCache(),
        _networkHintProvider = networkHintProvider,
        _onDecisionRecorded = onDecisionRecorded;

  final List<TransferTransport> _transports;
  final TransferRouteQualityCache _routeQualityCache;
  final String? Function()? _networkHintProvider;
  final void Function(AutoTransferDecisionDiagnostics diagnostics)?
      _onDecisionRecorded;
  final Duration probeTimeout;
  final double earlyExitScoreThreshold;
  AutoTransferDecisionDiagnostics? _lastDecision;

  AutoTransferDecisionDiagnostics? get lastDecision => _lastDecision;

  List<TransferRouteQualityEntry> routeQualityEntries() {
    return _routeQualityCache.activeEntries();
  }

  Future<AutoTransferResult> send(AutoTransferJob job) async {
    if (job.files.isEmpty) {
      throw StateError('No files selected.');
    }

    final networkHint = _networkHintProvider?.call();
    final targetKey = job.target.cacheKey(networkHint: networkHint);
    final allProbesCompleter = Completer<List<TransportProbeResult>>();
    final allProbes = <TransportProbeResult>[];
    final fastCompleter = Completer<List<TransportProbeResult>>();
    final activeProbesCount = _transports.length;

    void recordCompletion(TransportProbeResult result) {
      allProbes.add(result);
      if (!fastCompleter.isCompleted &&
          result.available &&
          result.score >= earlyExitScoreThreshold) {
        fastCompleter.complete(List.of(allProbes));
      }
      if (allProbes.length == activeProbesCount) {
        if (!fastCompleter.isCompleted) fastCompleter.complete(List.of(allProbes));
        if (!allProbesCompleter.isCompleted) allProbesCompleter.complete(List.of(allProbes));
      }
    }

    if (_transports.isEmpty) {
      fastCompleter.complete([]);
      allProbesCompleter.complete([]);
    } else {
      for (final transport in _transports) {
        safeTransferProbe(transport, job.target, probeTimeout).then(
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
    }

    var probes = await fastCompleter.future;
    if (job.target.kind == AutoTransferTargetKind.device &&
        probes.any((p) => p.transportId == SmartTransferConnectionSubtype.lanSocket && p.available) &&
        !probes.any((p) => p.transportId == SmartTransferConnectionSubtype.webrtcDirect)) {
      probes = await allProbesCompleter.future.timeout(
        const Duration(milliseconds: 20),
        onTimeout: () => List.of(allProbes),
      );
    }

    final scoreAdjustments = <String, double>{
      for (final probe in probes)
        probe.transportId: _routeQualityCache.scoreAdjustment(
          targetKey: targetKey,
          transportId: probe.transportId,
        ),
    };

    final attempts = <AutoTransferAttempt>[];
    final attemptedIds = <String>{};
    String? selectedTransportId;

    Future<AutoTransferResult?> tryRanked(List<TransportProbeResult> candidates) async {
      for (final probe in candidates) {
        if (attemptedIds.contains(probe.transportId)) continue;
        attemptedIds.add(probe.transportId);
        final transport = _transportById(probe.transportId);
        if (transport == null) continue;
        attempts.add(AutoTransferAttempt(
          transportId: probe.transportId,
          available: true,
          detail: probe.detail,
        ));
        try {
          final result = await transport.send(job, probeResult: probe);
          if (result.started) {
            _routeQualityCache.recordSuccess(
              targetKey: targetKey,
              transportId: result.transportId,
            );
            selectedTransportId = result.transportId;
            _recordDecision(
              target: job.target,
              targetKey: targetKey,
              networkHint: networkHint,
              selectedTransportId: selectedTransportId,
              probes: probes,
              scoreAdjustments: scoreAdjustments,
            );
            return AutoTransferResult(
              execution: result,
              attempts: attempts,
              diagnostics: _lastDecision,
            );
          }
          _routeQualityCache.recordFailure(
            targetKey: targetKey,
            transportId: probe.transportId,
          );
        } catch (error) {
          _routeQualityCache.recordFailure(
            targetKey: targetKey,
            transportId: probe.transportId,
          );
          attempts.add(AutoTransferAttempt(
            transportId: probe.transportId,
            available: true,
            failureReason: TransportFailureReason.failed,
            detail: error.toString(),
          ));
          Zap.log('AutoTransfer: ${probe.transportId} failed: $error');
        }
      }
      return null;
    }

    final initialRanked = probes.where((probe) => probe.available).toList()
      ..sort((a, b) {
        final aScore = _score(a, scoreAdjustments[a.transportId] ?? 0);
        final bScore = _score(b, scoreAdjustments[b.transportId] ?? 0);
        return bScore.compareTo(aScore);
      });

    final lanProbe = initialRanked.where((p) =>
        p.transportId == SmartTransferConnectionSubtype.lanSocket).firstOrNull;
    final remoteProbe = initialRanked.where((p) =>
        p.transportId == SmartTransferConnectionSubtype.webrtcDirect).firstOrNull;
    final lan = lanProbe == null ? null : _transportById(lanProbe.transportId);
    final remote = remoteProbe == null ? null : _transportById(remoteProbe.transportId);
    if (job.target.kind == AutoTransferTargetKind.device && lanProbe != null &&
        remoteProbe != null && lan?.supportsPreparation == true &&
        remote?.supportsPreparation == true) {
      final prepared = await racePreparedDeviceRoutes(
        job: job,
        lan: lan!, lanProbe: lanProbe,
        remote: remote!, remoteProbe: remoteProbe,
      );
      attemptedIds.addAll([lan.id, remote.id]);
      if (prepared != null) {
        attempts.add(AutoTransferAttempt(
          transportId: prepared.transportId, available: true,
          detail: 'Authenticated connection ready.',
        ));
        final execution = await prepared.commit();
        if (!execution.started) throw StateError('Prepared route could not send.');
        _routeQualityCache.recordSuccess(
          targetKey: targetKey, transportId: execution.transportId,
        );
        _recordDecision(
          target: job.target, targetKey: targetKey, networkHint: networkHint,
          selectedTransportId: execution.transportId, probes: probes,
          scoreAdjustments: scoreAdjustments,
        );
        return AutoTransferResult(
          execution: execution, attempts: attempts, diagnostics: _lastDecision,
        );
      }
    }

    final fastResult = await tryRanked(initialRanked);
    if (fastResult != null) return fastResult;

    probes = await allProbesCompleter.future;
    for (final probe in probes) {
      scoreAdjustments.putIfAbsent(
        probe.transportId,
        () => _routeQualityCache.scoreAdjustment(
          targetKey: targetKey,
          transportId: probe.transportId,
        ),
      );
    }
    final fallbackRanked = probes.where((p) => p.available).toList()
      ..sort((a, b) {
        final aScore = _score(a, scoreAdjustments[a.transportId] ?? 0);
        final bScore = _score(b, scoreAdjustments[b.transportId] ?? 0);
        return bScore.compareTo(aScore);
      });
    final fallbackResult = await tryRanked(fallbackRanked);
    if (fallbackResult != null) return fallbackResult;

    for (final probe in probes.where((probe) => !probe.available)) {
      attempts.add(AutoTransferAttempt(
        transportId: probe.transportId,
        available: false,
        failureReason: probe.failureReason,
        detail: probe.detail,
      ));
    }
    _recordDecision(
      target: job.target,
      targetKey: targetKey,
      networkHint: networkHint,
      selectedTransportId: selectedTransportId,
      probes: probes,
      scoreAdjustments: scoreAdjustments,
    );
    throw StateError('No available transfer route could start.');
  }

  double _score(TransportProbeResult probe, double qualityAdjustment) {
    return probe.score + qualityAdjustment;
  }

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

  TransferTransport? _transportById(String id) {
    return _transports.firstWhereOrNull((transport) => transport.id == id);
  }
}
