import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';

abstract class TransferTransport {
  const TransferTransport();

  String get id;

  Duration get probeTimeout => const Duration(milliseconds: 1800);
  bool get supportsPreparation => false;

  Future<TransportProbeResult> probe(AutoTransferTarget target);

  /// Establish an authenticated route without sending file bytes.
  Future<PreparedTransferRoute?> prepare(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  }) async =>
      null;

  Future<TransferExecutionResult> send(
    AutoTransferJob job, {
    TransportProbeResult? probeResult,
  });

  Future<void> cancel(String transferId) async {}
}

abstract class PreparedTransferRoute {
  String get transportId;
  Future<TransferExecutionResult> commit();
  Future<void> dispose();
}
