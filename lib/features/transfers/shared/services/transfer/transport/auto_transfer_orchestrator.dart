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
part 'auto_transfer_send_run.dart';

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
    final run = _AutoSendRun(this, job, networkHint);
    final probeRun = _startProbes(
      transports,
      job.target,
      effectiveProbeTimeout,
    );
    return run.execute(probeRun);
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
