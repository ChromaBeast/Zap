import 'dart:async';

import 'transfer_transport.dart';
import 'transfer_transport_models.dart';

Future<TransportProbeResult> safeTransferProbe(
  TransferTransport transport,
  AutoTransferTarget target,
  Duration defaultTimeout,
) async {
  try {
    final timeout = transport.probeTimeout != const Duration(milliseconds: 1800)
        ? transport.probeTimeout
        : defaultTimeout;
    return await transport.probe(target).timeout(timeout);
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
