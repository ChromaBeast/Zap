import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';

class AutoTransferOrchestrator {
  AutoTransferOrchestrator({
    required List<TransferTransport> transports,
    TransferRouteQualityCache? routeQualityCache,
    String? Function()? networkHintProvider,
    void Function(AutoTransferDecisionDiagnostics diagnostics)?
        onDecisionRecorded,
    this.probeTimeout = const Duration(milliseconds: 1800),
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
    final completedProbes = <TransportProbeResult>[];
    final activeProbesCount = _transports.length;
    final completer = Completer<List<TransportProbeResult>>();

    if (_transports.isEmpty) {
      completer.complete([]);
    } else {
      var completedCount = 0;
      for (final transport in _transports) {
        _safeProbe(transport, job.target).then((result) {
          if (completer.isCompleted) return;
          completedProbes.add(result);
          completedCount++;

          final scoreAdj = _routeQualityCache.scoreAdjustment(
            targetKey: targetKey,
            transportId: result.transportId,
          );
          final finalScore = _score(result, scoreAdj);
          if (result.available && finalScore >= 80.0) {
            completer.complete(completedProbes);
            return;
          }

          if (completedCount == activeProbesCount) {
            completer.complete(completedProbes);
          }
        }).catchError((_) {
          if (completer.isCompleted) return;
          completedCount++;
          if (completedCount == activeProbesCount) {
            completer.complete(completedProbes);
          }
        });
      }
    }

    final probes = await completer.future;

    final scoreAdjustments = <String, double>{
      for (final probe in probes)
        probe.transportId: _routeQualityCache.scoreAdjustment(
          targetKey: targetKey,
          transportId: probe.transportId,
        ),
    };

    final attempts = <AutoTransferAttempt>[];
    final ranked = probes.where((probe) => probe.available).toList()
      ..sort((a, b) {
        final aScore = _score(a, scoreAdjustments[a.transportId] ?? 0);
        final bScore = _score(b, scoreAdjustments[b.transportId] ?? 0);
        return bScore.compareTo(aScore);
      });

    String? selectedTransportId;

    for (final probe in ranked) {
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

  Future<TransportProbeResult> _safeProbe(
    TransferTransport transport,
    AutoTransferTarget target,
  ) async {
    try {
      final timeoutDuration = transport.probeTimeout != const Duration(milliseconds: 1800)
          ? transport.probeTimeout
          : probeTimeout;
      return await transport.probe(target).timeout(timeoutDuration);
    } on TimeoutException {
      return TransportProbeResult.unavailable(
        transportId: transport.id,
        routeKind: 'unknown',
        connectionSubtype: 'unknown',
        failureReason: TransportFailureReason.timeout,
        detail: 'Probe timed out.',
      );
    } catch (error) {
      return TransportProbeResult.unavailable(
        transportId: transport.id,
        routeKind: 'unknown',
        connectionSubtype: 'unknown',
        failureReason: TransportFailureReason.failed,
        detail: error.toString(),
      );
    }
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
