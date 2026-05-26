import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';

void main() {
  group('TransferHistoryMetadata', () {
    test('survives JSON serialization round-trip', () {
      final original = TransferHistoryMetadata(
        historyId: 'history-1',
        transferId: 'transfer-1',
        batchId: 'batch-1',
        routeType: TransferRouteType.direct,
        encrypted: true,
        verificationState: TransferVerificationState.verified,
        senderLabel: 'Alice',
        receiverLabel: 'Bob',
        savedPath: '/downloads/file.txt',
        sourcePath: '/documents/file.txt',
        targetKind: TransferTargetKind.device,
        targetUid: 'user-2',
        targetDeviceId: 'device-2',
        sourceDeviceId: 'device-1',
        startedAt: DateTime(2026, 1, 15, 10, 30),
        completedAt: DateTime(2026, 1, 15, 10, 35),
        authorizationMode: 'friends',
        status: 'completed',
      );

      final json = original.toJson();
      final restored = TransferHistoryMetadata.fromJson(json);

      expect(restored.historyId, original.historyId);
      expect(restored.transferId, original.transferId);
      expect(restored.batchId, original.batchId);
      expect(restored.routeType, original.routeType);
      expect(restored.encrypted, original.encrypted);
      expect(restored.verificationState, original.verificationState);
      expect(restored.senderLabel, original.senderLabel);
      expect(restored.receiverLabel, original.receiverLabel);
      expect(restored.savedPath, original.savedPath);
      expect(restored.sourcePath, original.sourcePath);
      expect(restored.targetKind, original.targetKind);
      expect(restored.targetUid, original.targetUid);
      expect(restored.targetDeviceId, original.targetDeviceId);
      expect(restored.sourceDeviceId, original.sourceDeviceId);
      expect(restored.authorizationMode, original.authorizationMode);
      expect(restored.status, original.status);
    });

    test('handles minimal metadata with defaults', () {
      final minimal = TransferHistoryMetadata(
        historyId: 'history-2',
      );

      final json = minimal.toJson();
      final restored = TransferHistoryMetadata.fromJson(json);

      expect(restored.historyId, 'history-2');
      expect(restored.routeType, TransferRouteType.unknown);
      expect(restored.encrypted, false);
      expect(restored.verificationState, TransferVerificationState.none);
      expect(restored.targetKind, TransferTargetKind.unknown);
      expect(restored.senderLabel, isNull);
      expect(restored.receiverLabel, isNull);
    });
  });
}
