import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/nearby_send_result.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/smart_transfer_gateways.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/auto_transfer_orchestrator.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/smart_transfer_transport_adapters.dart';
import 'package:zap/features/transfers/shared/services/transfer/transport/transfer_transport_models.dart';
import 'package:zap/shared/models/shareable_file.dart';

import '../../../../../../support/smart_transfer_test_support.dart';

class _Local extends FakeLocalGateway
    implements SmartTransferLocalResultGateway {
  _Local(this.result);
  final NearbySendResult result;

  @override
  Future<NearbySendResult> sendFilesToPeerWithResult(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
  }) async {
    expect(silentFailure, isTrue);
    sentPeers.add(peer);
    return result;
  }

  @override
  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
  }) =>
      throw StateError('Adapter must use lifecycle evidence');
}

class _ThrowingLocal extends FakeLocalGateway {
  @override
  Future<bool> sendFilesToPeer(
    LocalNearbyPeer peer,
    List<ShareableFile> files, {
    List<String>? transferIds,
    Duration handshakeTimeout = const Duration(seconds: 4),
    bool silentFailure = false,
  }) async =>
      throw StateError('Upload acknowledgement lost');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final peer = samplePeer(uid: 'me', deviceId: 'device-2');
  final job = AutoTransferJob(
    target: AutoTransferTarget.nearbyPeer(peer, device: sampleDevice()),
    files: [sampleFile(), sampleFile()],
  );

  for (final status in [
    NearbySendStatus.cancelled,
    NearbySendStatus.rejected,
    NearbySendStatus.partialFailure,
    NearbySendStatus.failed,
  ]) {
    test('compat $status stops Auto before remote fallback', () async {
      final local = _Local(NearbySendResult(status));
      final remote = FakeRemoteGateway();
      final result = await AutoTransferOrchestrator(transports: [
        NearbyCompatTransferTransport(localNearbyService: local),
        RemoteSendTransferTransport(remoteGateway: remote),
      ]).send(job);
      expect(result.execution.terminalFailure, isTrue);
      expect(result.execution.started, isFalse);
      expect(local.sentPeers, [peer]);
      expect(remote.deviceBatchCalls + remote.friendBatchCalls, 0);
    });
  }

  test('compat definite connection failure falls back to remote once',
      () async {
    final local = _Local(const NearbySendResult(NearbySendStatus.safeFailure));
    final remote = FakeRemoteGateway();
    final result = await AutoTransferOrchestrator(transports: [
      NearbyCompatTransferTransport(localNearbyService: local),
      RemoteSendTransferTransport(remoteGateway: remote),
    ]).send(job);
    expect(result.execution.localLane, isFalse);
    expect(local.sentPeers, [peer]);
    expect(remote.deviceBatchCalls, 1);
  });

  test('compat unexpected send exception cannot resend the batch', () async {
    final remote = FakeRemoteGateway();
    final result = await AutoTransferOrchestrator(transports: [
      NearbyCompatTransferTransport(localNearbyService: _ThrowingLocal()),
      RemoteSendTransferTransport(remoteGateway: remote),
    ]).send(job);
    expect(result.execution.terminalFailure, isTrue);
    expect(remote.deviceBatchCalls, 0);
  });

  test('accepted verification timeout and later upload failure are terminal',
      () {
    final attempt = NearbySendAttempt()..receiverAccepted();
    expect(attempt.failure(TimeoutException('Verification')).terminalFailure,
        isTrue);
    attempt.payloadAttempted();
    expect(attempt.failure(StateError('Second file failed')).status,
        NearbySendStatus.partialFailure);
    attempt.cancelled();
    expect(attempt.completed.status, NearbySendStatus.cancelled);
    expect(attempt.failure(StateError('Later file')).status,
        NearbySendStatus.cancelled);
  });

  test('request reset and timeout are uncertain; refused connection is safe',
      () {
    final reset = SocketException('Reset', osError: OSError('Reset', 54));
    final refused = SocketException('Refused', osError: OSError('Refused', 61));
    expect(isNearbyConnectionFailure(reset), isFalse);
    expect(isNearbyConnectionFailure(refused), isTrue);
    final attempt = NearbySendAttempt();
    expect(
        attempt
            .failure(TimeoutException('Receiver decision'),
                uncertainRequest: true)
            .terminalFailure,
        isTrue);
    expect(attempt.failure(refused).terminalFailure, isFalse);
  });
}
