import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/models/transfer_runtime_models.dart';

void main() {
  group('TransferRuntimeSnapshot', () {
    test('fromMap tolerates missing optional metric fields', () {
      final snapshot = TransferRuntimeSnapshot.fromMap({
        'fileName': 'a.bin',
        'fileSize': 10,
        'recipientUid': 'u1',
        'progress': 0.5,
        'status': TransferProgressStatus.transferring,
        'stage': TransferRuntimeStage.transferring,
        'startedAt': 1,
        'updatedAt': 2,
        'bytesTransferred': 5,
        'totalBytes': 10,
        'senderState': TransferRuntimeEndpointState.transferring,
        'receiverState': TransferRuntimeEndpointState.transferring,
      });

      expect(snapshot.routePlanLatencyMs, isNull);
      expect(snapshot.handshakeLatencyMs, isNull);
      expect(snapshot.transferStartLatencyMs, isNull);
      expect(snapshot.peakThroughputKbps, isNull);
      expect(snapshot.retryCount, isNull);
      expect(snapshot.chunkSizeBytes, isNull);
      expect(snapshot.pacingDelayMs, isNull);
    });

    test('toJson includes new metric fields when present', () {
      const snapshot = TransferRuntimeSnapshot(
        fileName: 'a.bin',
        fileSize: 10,
        recipientUid: 'u1',
        progress: 0.5,
        status: TransferProgressStatus.transferring,
        stage: TransferRuntimeStage.transferring,
        startedAt: 1,
        updatedAt: 2,
        bytesTransferred: 5,
        totalBytes: 10,
        senderState: TransferRuntimeEndpointState.transferring,
        receiverState: TransferRuntimeEndpointState.transferring,
        routePlanLatencyMs: 12,
        handshakeLatencyMs: 34,
        transferStartLatencyMs: 56,
        peakThroughputKbps: 789,
        retryCount: 2,
        chunkSizeBytes: 16384,
        pacingDelayMs: 5,
      );

      final json = snapshot.toJson();
      expect(json['routePlanLatencyMs'], 12);
      expect(json['handshakeLatencyMs'], 34);
      expect(json['transferStartLatencyMs'], 56);
      expect(json['peakThroughputKbps'], 789);
      expect(json['retryCount'], 2);
      expect(json['chunkSizeBytes'], 16384);
      expect(json['pacingDelayMs'], 5);
    });
  });
}

