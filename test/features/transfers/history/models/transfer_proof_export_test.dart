import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/models/transfer_proof_export.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

void main() {
  test('a shared proof does not reveal where files are on this device', () {
    final json = TransferProofExportV1(
      generatedAt: DateTime(2026),
      entries: [
        TransferHistoryTableData(
          id: 'h1',
          fileName: 'plan.pdf',
          fileSize: 10,
          userOrDeviceName: 'Pixel',
          isSender: false,
          timestamp: DateTime(2026),
          status: 'completed',
          filePath: '/home/asha/Private/plan.pdf',
        ),
      ],
      metadata: const TransferHistoryMetadata(
        historyId: 'h1',
        savedPath: '/home/asha/Private/plan.pdf',
      ),
    ).toJsonString();

    expect(json, contains('plan.pdf'));
    expect(json, isNot(contains('asha')));
  });
}
