import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_quality_cache.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/prepared_transfer_race.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_route_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_probe.dart';

part 'auto_transfer_orchestrator_diagnostics.dart';
part 'auto_transfer_mode_policy.dart';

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
    if (job.files.isEmpty) throw StateError('No files selected.');

    final transports = _transportsForMode(_transports, job.mode);
    final networkHint = _networkHintProvider?.call();
    final effectiveProbeTimeout = (job.target.device == null && job.target.nearbyPeer == null) ? const Duration(milliseconds: 800) : probeTimeout; // trim probe wait for remote-only peers
    final targetKey = job.target.cacheKey(networkHint: networkHint);
    final allProbesCompleter = Completer<List<TransportProbeResult>>();
    final allProbes = <TransportProbeResult>[];
    final fastCompleter = Completer<List<TransportProbeResult>>();
    final activeProbesCount = transports.length;
    final peer = job.target.nearbyPeer;
    final nearbyId = peer == null
        ? null
        : peer.publicKey == 'nearby-native'
            ? SmartTransferConnectionSubtype.nearbyNative
            : SmartTransferConnectionSubtype.nearbyCompat;
    final waitForNearby = transports.any((t) => t.id == nearbyId);

    void recordCompletion(TransportProbeResult result) {
      allProbes.add(result);
      if (!fastCompleter.isCompleted &&
          (!waitForNearby || allProbes.any((p) => p.transportId == nearbyId)) &&
          allProbes
              .any((p) => p.available && p.score >= earlyExitScoreThreshold)) {
        fastCompleter.complete(List.of(allProbes));
      }
      if (allProbes.length == activeProbesCount) {
        if (!fastCompleter.isCompleted) {
          fastCompleter.complete(List.of(allProbes));
        }
        if (!allProbesCompleter.isCompleted) {
          allProbesCompleter.complete(List.of(allProbes));
        }
      }
    }

    if (transports.isEmpty) {
      fastCompleter.complete([]);
      allProbesCompleter.complete([]);
    } else {
      for (final transport in transports) {
        safeTransferProbe(transport, job.target, effectiveProbeTimeout).then(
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
    if (job.target.device != null &&
        probes.any((p) =>
            p.transportId == SmartTransferConnectionSubtype.lanSocket &&
            p.available) &&
        !probes.any((p) =>
            p.transportId == SmartTransferConnectionSubtype.webrtcDirect)) {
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

    Future<AutoTransferResult?> tryRanked(
      List<TransportProbeResult> candidates, {
      PreparedTransferRoute? prepared,
    }) async {
      for (final probe in candidates) {
        if (attemptedIds.contains(probe.transportId)) continue;
        attemptedIds.add(probe.transportId);
        final transport = _transportById(probe.transportId);
        if (transport == null) continue;
        attempts.add(AutoTransferAttempt(
          transportId: probe.transportId,
          available: true,
          detail: prepared == null ? probe.detail : AppCopy.text('ui3d54363b'),
        ));
        try {
          final result = prepared == null
              ? await transport.send(job, probeResult: probe)
              : await prepared.commit();
          if (result.started || result.terminalFailure) {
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

    final lanProbe = initialRanked
        .where((p) => p.transportId == SmartTransferConnectionSubtype.lanSocket)
        .firstOrNull;
    final remoteProbe = initialRanked
        .where(
            (p) => p.transportId == SmartTransferConnectionSubtype.webrtcDirect)
        .firstOrNull;
    final lan = lanProbe == null ? null : _transportById(lanProbe.transportId);
    final remote =
        remoteProbe == null ? null : _transportById(remoteProbe.transportId);
    final nearbyProbe =
        initialRanked.where((p) => p.transportId == nearbyId).firstOrNull;
    if (nearbyProbe != null) {
      // Give LAN its usual head start, then try the selected local peer before
      // preparing an internet route. Dispose a LAN connection that arrives late.
      if (lan?.supportsPreparation == true) {
        var abandoned = false;
        final preparation = lan!.prepare(job, probeResult: lanProbe).then(
          (route) {
            if (!abandoned) return route;
            if (route != null) unawaited(route.dispose());
            return null;
          },
          onError: (Object _) => null,
        );
        final prepared = await preparation.timeout(
          const Duration(milliseconds: 150),
          onTimeout: () {
            abandoned = true;
            return null;
          },
        );
        if (prepared != null) {
          final result = await tryRanked([lanProbe!], prepared: prepared);
          if (result != null) return result;
        }
      }
      final result = await tryRanked([nearbyProbe]);
      if (result != null) return result;
    }
    if (job.target.device != null &&
        lanProbe != null &&
        !attemptedIds.contains(lanProbe.transportId) &&
        remoteProbe != null &&
        lan?.supportsPreparation == true &&
        remote?.supportsPreparation == true) {
      final prepared = await racePreparedDeviceRoutes(
        job: job,
        lan: lan!,
        lanProbe: lanProbe,
        remote: remote!,
        remoteProbe: remoteProbe,
      );
      if (prepared != null) {
        final probe = prepared.transportId == lan.id ? lanProbe : remoteProbe;
        final result = await tryRanked([probe], prepared: prepared);
        if (result != null) return result;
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
    throw StateError(_unavailableRouteMessage(job.mode));
  }

  TransferTransport? _transportById(String id) =>
      _transports.firstWhereOrNull((transport) => transport.id == id);
}
