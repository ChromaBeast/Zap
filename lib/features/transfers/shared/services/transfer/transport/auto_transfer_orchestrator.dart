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
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_route_kill_switch.dart';

part 'auto_transfer_orchestrator_diagnostics.dart';
part 'auto_transfer_probe_run.dart';

class AutoTransferOrchestrator {
  AutoTransferOrchestrator({
    required List<TransferTransport> transports,
    TransferRouteQualityCache? routeQualityCache,
    String? Function()? networkHintProvider,
    Set<String> Function()? disabledRoutesProvider,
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
        _disabledRoutesProvider = disabledRoutesProvider,
        _onDecisionRecorded = onDecisionRecorded;

  final List<TransferTransport> _transports;
  final TransferRouteQualityCache _routeQualityCache;
  final String? Function()? _networkHintProvider;
  final Set<String> Function()? _disabledRoutesProvider;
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

    final transports = withoutDisabledRoutes(
      _transportsForMode(_transports, job.mode),
      _disabledRoutesProvider?.call() ?? const <String>{},
      (transport) => transport.id,
    );
    final networkHint = _networkHintProvider?.call();
    final effectiveProbeTimeout =
        (job.target.device == null && job.target.nearbyPeer == null)
            ? const Duration(milliseconds: 800)
            : probeTimeout; // trim probe wait for remote-only peers
    final targetKey = job.target.cacheKey(networkHint: networkHint);
    final probeRun = _startProbes(
      transports,
      job.target,
      effectiveProbeTimeout,
    );
    final allProbesCompleter = probeRun.all;
    final nearbyId = probeRun.nearbyId;
    var probes = await probeRun.fast;
    if (job.target.device != null &&
        probes.any((p) =>
            p.transportId == SmartTransferConnectionSubtype.lanSocket &&
            p.available) &&
        !probes.any((p) =>
            p.transportId == SmartTransferConnectionSubtype.webrtcDirect)) {
      probes = await allProbesCompleter.future.timeout(
        const Duration(milliseconds: 20),
        onTimeout: () => List.of(probeRun.completed),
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
            // A terminal failure still ends routing (the batch must not be
            // resent), but it is not evidence that the route is good.
            if (result.started) {
              _routeQualityCache.recordSuccess(
                targetKey: targetKey,
                transportId: result.transportId,
              );
            } else {
              _routeQualityCache.recordFailure(
                targetKey: targetKey,
                transportId: result.transportId,
              );
            }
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
    // The secure friend LAN route outranks the generic nearby route for the
    // same peer, so it must not be skipped by the nearby-first branch below.
    final friendLanProbe = initialRanked
        .where((p) => p.transportId == _friendLanTransportId)
        .firstOrNull;
    if (nearbyProbe != null && friendLanProbe != null) {
      final result = await tryRanked([friendLanProbe]);
      if (result != null) return result;
    }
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

const _friendLanTransportId = 'friend_lan_secure';

List<TransferTransport> _transportsForMode(
  List<TransferTransport> transports,
  TransferSendMode mode,
) =>
    transports
        .where((transport) => switch (mode) {
              TransferSendMode.auto => true,
              TransferSendMode.remote =>
                transport.id == SmartTransferConnectionSubtype.webrtcDirect,
              TransferSendMode.local => {
                  SmartTransferConnectionSubtype.lanSocket,
                  SmartTransferConnectionSubtype.nearbyNative,
                  SmartTransferConnectionSubtype.nearbyCompat,
                  _friendLanTransportId,
                }.contains(transport.id),
            })
        .toList();

String _unavailableRouteMessage(TransferSendMode mode) => mode ==
        TransferSendMode.local
    ? 'Local connection unavailable. Connect both devices to the same Wi-Fi or hotspot, or choose Remote.'
    : 'No available transfer route could start.';

double _score(TransportProbeResult probe, double qualityAdjustment) =>
    probe.score + qualityAdjustment;
