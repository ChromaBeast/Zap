import 'package:zap/l10n/app_copy.dart';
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
      detail: AppCopy.text('uie030dc74'),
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
