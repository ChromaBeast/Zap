import 'dart:async';

import 'transfer_transport.dart';
import 'transfer_transport_models.dart';

/// Races authenticated readiness; file bytes are committed by the caller once.
Future<PreparedTransferRoute?> racePreparedDeviceRoutes({
  required AutoTransferJob job,
  required TransferTransport lan,
  required TransportProbeResult lanProbe,
  required TransferTransport remote,
  required TransportProbeResult remoteProbe,
  Duration remoteHeadStart = const Duration(milliseconds: 150),
}) async {
  final winner = Completer<PreparedTransferRoute?>();
  var finished = 0;
  var remoteStarted = false;

  void settled(PreparedTransferRoute? route) {
    finished++;
    if (route != null) {
      if (!winner.isCompleted) {
        winner.complete(route);
      } else {
        unawaited(route.dispose());
      }
    }
    if (finished == 2 && !winner.isCompleted) winner.complete(null);
  }

  void startRemote() {
    if (remoteStarted || winner.isCompleted) return;
    remoteStarted = true;
    remote
        .prepare(job, probeResult: remoteProbe)
        .then(settled, onError: (Object _) => settled(null));
  }

  lan.prepare(job, probeResult: lanProbe).then((route) {
    settled(route);
    if (route == null) startRemote();
  }, onError: (Object _) {
    settled(null);
    startRemote();
  });
  Timer(remoteHeadStart, startRemote);
  return winner.future;
}
