import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_send_mode.dart';
import 'package:zap/shared/models/device_model.dart';
import 'package:zap/shared/models/shareable_file.dart';

void main() {
  for (final mode in [TransferSendMode.local, TransferSendMode.remote]) {
    test('${mode.name} never probes or sends using the other mode', () async {
      final local = _Route('lan_socket');
      final remote = _Route('webrtc_direct');
      final native = _Route('nearby_native');
      final result =
          await AutoTransferOrchestrator(transports: [local, remote, native])
              .send(_job(mode));
      final allowed = mode == TransferSendMode.local ? local : remote;
      final excluded = mode == TransferSendMode.local ? remote : local;
      expect(result.execution.transportId, allowed.id);
      expect(allowed.sends, 1);
      expect(excluded.probes, 0);
      expect(excluded.sends, 0);
      // Nearby Native is a local route: Local may probe it, Remote never does.
      if (mode == TransferSendMode.remote) expect(native.probes, 0);
      expect(native.sends, 0);
    });
    test('${mode.name} failure does not fall back to the other mode', () async {
      final local =
          _Route('lan_socket', starts: mode != TransferSendMode.local);
      final remote =
          _Route('webrtc_direct', starts: mode != TransferSendMode.remote);
      await expectLater(
          AutoTransferOrchestrator(transports: [local, remote])
              .send(_job(mode)),
          throwsStateError);
      expect((mode == TransferSendMode.local ? remote : local).probes, 0);
    });
  }
  test('Auto does not resend after a local terminal failure', () async {
    final local = _Route('lan_socket', starts: false, terminalFailure: true);
    final remote = _Route('webrtc_direct');
    final result = await AutoTransferOrchestrator(transports: [local, remote])
        .send(_job(TransferSendMode.auto));
    expect(result.execution.terminalFailure, isTrue);
    expect(remote.sends, 0);
  });
  test('Auto can fall back from LAN to WebRTC', () async {
    final local = _Route('lan_socket', starts: false);
    final remote = _Route('webrtc_direct');
    final result = await AutoTransferOrchestrator(transports: [local, remote])
        .send(_job(TransferSendMode.auto));
    expect(result.execution.transportId, remote.id);
    expect(local.sends, 1);
    expect(remote.sends, 1);
  });
}

AutoTransferJob _job(TransferSendMode mode) => AutoTransferJob(
      mode: mode,
      target: AutoTransferTarget.device(
          DeviceModel(
              id: 'recipient',
              name: 'Laptop',
              os: 'windows',
              lastSeen: DateTime.now(),
              isOnline: true),
          ownerUid: 'owner'),
      files: [ShareableFile(name: 'file', size: 1, path: '/tmp/file')],
    );

class _Route extends TransferTransport {
  _Route(this.id, {this.starts = true, this.terminalFailure = false});
  @override
  final String id;
  final bool starts;
  final bool terminalFailure;
  int probes = 0;
  int sends = 0;
  @override
  Future<TransportProbeResult> probe(AutoTransferTarget target) async {
    probes++;
    return TransportProbeResult.available(
        transportId: id,
        routeKind: id,
        connectionSubtype: id,
        score: id == 'lan_socket' ? 100 : 25);
  }

  @override
  Future<TransferExecutionResult> send(AutoTransferJob job,
      {TransportProbeResult? probeResult}) async {
    sends++;
    return TransferExecutionResult(
        transportId: id,
        started: starts,
        terminalFailure: terminalFailure,
        routeKind: id,
        connectionSubtype: id,
        localLane: id != 'webrtc_direct');
  }
}
