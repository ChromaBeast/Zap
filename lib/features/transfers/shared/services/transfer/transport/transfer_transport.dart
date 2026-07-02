import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';

abstract class TransferTransport {
  const TransferTransport();

  String get id;

  Duration get probeTimeout => const Duration(milliseconds: 1800);

  Future<TransportProbeResult> probe(AutoTransferTarget target);

  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  });

  Future<void> cancel(String transferId) async {}
}
