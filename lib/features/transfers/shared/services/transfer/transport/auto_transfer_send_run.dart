part of 'auto_transfer_orchestrator.dart';

/// State of one [AutoTransferOrchestrator.send]: the probes, what was
/// attempted, and the ranked routes tried in order.
class _AutoSendRun {
  _AutoSendRun(this._orchestrator, this._job, this._networkHint)
      : _targetKey = _job.target.cacheKey(networkHint: _networkHint);

  final AutoTransferOrchestrator _orchestrator;
  final AutoTransferJob _job;
  final String? _networkHint;
  final String _targetKey;
  late List<TransportProbeResult> _probes;
  late Map<String, double> _scoreAdjustments;
  final _attempts = <AutoTransferAttempt>[];
  final _attemptedIds = <String>{};
  String? _selectedTransportId;

  Future<AutoTransferResult> execute(_ProbeRun probeRun) async {
    final allProbesCompleter = probeRun.all;
    _probes = await probeRun.fast;
    if (_job.target.device != null &&
        _probes.any((p) =>
            p.transportId == SmartTransferConnectionSubtype.lanSocket &&
            p.available) &&
        !_probes.any((p) =>
            p.transportId == SmartTransferConnectionSubtype.webrtcDirect)) {
      _probes = await allProbesCompleter.future.timeout(
        const Duration(milliseconds: 20),
        onTimeout: () => List.of(probeRun.completed),
      );
    }

    _scoreAdjustments = <String, double>{
      for (final probe in _probes)
        probe.transportId: _orchestrator._routeQualityCache.scoreAdjustment(
          targetKey: _targetKey,
          transportId: probe.transportId,
        ),
    };

    final initialRanked = _rankAvailable();
    final preferred =
        await _tryPreferredRoutes(initialRanked, probeRun.nearbyId);
    if (preferred != null) return preferred;

    final fastResult = await _tryRanked(initialRanked);
    if (fastResult != null) return fastResult;

    _probes = await allProbesCompleter.future;
    for (final probe in _probes) {
      _scoreAdjustments.putIfAbsent(
        probe.transportId,
        () => _orchestrator._routeQualityCache.scoreAdjustment(
          targetKey: _targetKey,
          transportId: probe.transportId,
        ),
      );
    }
    final fallbackResult = await _tryRanked(_rankAvailable());
    if (fallbackResult != null) return fallbackResult;

    _recordUnavailableProbes();
    throw StateError(_unavailableRouteMessage(_job.mode));
  }

  List<TransportProbeResult> _rankAvailable() =>
      _probes.where((probe) => probe.available).toList()
        ..sort((a, b) {
          final aScore = _score(a, _scoreAdjustments[a.transportId] ?? 0);
          final bScore = _score(b, _scoreAdjustments[b.transportId] ?? 0);
          return bScore.compareTo(aScore);
        });

  void _recordUnavailableProbes() {
    for (final probe in _probes.where((probe) => !probe.available)) {
      _attempts.add(AutoTransferAttempt(
        transportId: probe.transportId,
        available: false,
        failureReason: probe.failureReason,
        detail: probe.detail,
      ));
    }
    _recordFinalDecision();
  }

  void _recordFinalDecision() {
    _orchestrator._recordDecision(
      target: _job.target,
      targetKey: _targetKey,
      networkHint: _networkHint,
      selectedTransportId: _selectedTransportId,
      probes: _probes,
      scoreAdjustments: _scoreAdjustments,
    );
  }

  /// Local-first routes: friend LAN, then LAN or the nearby peer, then a
  /// prepared LAN/remote race for a known device.
  Future<AutoTransferResult?> _tryPreferredRoutes(
    List<TransportProbeResult> initialRanked,
    String? nearbyId,
  ) async {
    TransportProbeResult? probeFor(String? id) =>
        initialRanked.where((p) => p.transportId == id).firstOrNull;
    final lanProbe = probeFor(SmartTransferConnectionSubtype.lanSocket);
    final remoteProbe = probeFor(SmartTransferConnectionSubtype.webrtcDirect);
    final lan = lanProbe == null
        ? null
        : _orchestrator._transportById(lanProbe.transportId);
    final remote = remoteProbe == null
        ? null
        : _orchestrator._transportById(remoteProbe.transportId);
    final nearbyProbe = probeFor(nearbyId);
    // The secure friend LAN route outranks the generic nearby route for the
    // same peer, so it must not be skipped by the nearby-first branch below.
    final friendLanProbe = probeFor(_friendLanTransportId);
    if (nearbyProbe != null && friendLanProbe != null) {
      final result = await _tryRanked([friendLanProbe]);
      if (result != null) return result;
    }
    if (nearbyProbe != null) {
      final result = await _tryNearbyFirst(lan, lanProbe, nearbyProbe);
      if (result != null) return result;
    }
    if (_job.target.device != null &&
        lanProbe != null &&
        !_attemptedIds.contains(lanProbe.transportId) &&
        remoteProbe != null &&
        lan?.supportsPreparation == true &&
        remote?.supportsPreparation == true) {
      return _tryPreparedDeviceRace(lan!, lanProbe, remote!, remoteProbe);
    }
    return null;
  }

  Future<AutoTransferResult?> _tryNearbyFirst(
    TransferTransport? lan,
    TransportProbeResult? lanProbe,
    TransportProbeResult nearbyProbe,
  ) async {
    // Give LAN its usual head start, then try the selected local peer before
    // preparing an internet route. Dispose a LAN connection that arrives late.
    if (lan?.supportsPreparation == true) {
      var abandoned = false;
      final preparation = lan!.prepare(_job, probeResult: lanProbe).then(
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
        final result = await _tryRanked([lanProbe!], prepared: prepared);
        if (result != null) return result;
      }
    }
    return _tryRanked([nearbyProbe]);
  }

  Future<AutoTransferResult?> _tryPreparedDeviceRace(
    TransferTransport lan,
    TransportProbeResult lanProbe,
    TransferTransport remote,
    TransportProbeResult remoteProbe,
  ) async {
    final prepared = await racePreparedDeviceRoutes(
      job: _job,
      lan: lan,
      lanProbe: lanProbe,
      remote: remote,
      remoteProbe: remoteProbe,
    );
    if (prepared == null) return null;
    final probe = prepared.transportId == lan.id ? lanProbe : remoteProbe;
    return _tryRanked([probe], prepared: prepared);
  }

  Future<AutoTransferResult?> _tryRanked(
    List<TransportProbeResult> candidates, {
    PreparedTransferRoute? prepared,
  }) async {
    for (final probe in candidates) {
      if (_attemptedIds.contains(probe.transportId)) continue;
      _attemptedIds.add(probe.transportId);
      final transport = _orchestrator._transportById(probe.transportId);
      if (transport == null) continue;
      _attempts.add(AutoTransferAttempt(
        transportId: probe.transportId,
        available: true,
        detail: prepared == null ? probe.detail : AppCopy.text('ui3d54363b'),
      ));
      try {
        final result = prepared == null
            ? await transport.send(_job, probeResult: probe)
            : await prepared.commit();
        if (result.started || result.terminalFailure) {
          return _finishWith(result);
        }
        _orchestrator._routeQualityCache.recordFailure(
          targetKey: _targetKey,
          transportId: probe.transportId,
        );
      } catch (error) {
        _orchestrator._routeQualityCache.recordFailure(
          targetKey: _targetKey,
          transportId: probe.transportId,
        );
        _attempts.add(AutoTransferAttempt(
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

  AutoTransferResult _finishWith(TransferExecutionResult result) {
    // A terminal failure still ends routing (the batch must not be
    // resent), but it is not evidence that the route is good.
    if (result.started) {
      _orchestrator._routeQualityCache.recordSuccess(
        targetKey: _targetKey,
        transportId: result.transportId,
      );
    } else {
      _orchestrator._routeQualityCache.recordFailure(
        targetKey: _targetKey,
        transportId: result.transportId,
      );
    }
    _selectedTransportId = result.transportId;
    _recordFinalDecision();
    return AutoTransferResult(
      execution: result,
      attempts: _attempts,
      diagnostics: _orchestrator._lastDecision,
    );
  }
}
