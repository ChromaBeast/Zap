import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';

void main() {
  TransferHistoryTableData entry({
    required String status,
  }) {
    return TransferHistoryTableData(
      id: 'transfer-1',
      fileName: 'file.txt',
      fileSize: 1024,
      userOrDeviceName: 'Peer',
      isSender: true,
      timestamp: DateTime(2026, 4, 5, 12),
      status: status,
      filePath: 'C:/tmp/file.txt',
    );
  }

  test('historyStatusPresentationForEntry normalizes cancelled status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'failed'),
      metadata: const TransferHistoryMetadata(
        historyId: 'history-1',
        status: 'cancelled',
      ),
    );

    expect(presentation.label, 'Cancelled');
  });

  test('historyStatusPresentationForEntry normalizes timed out status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'failed'),
      metadata: const TransferHistoryMetadata(
        historyId: 'history-1',
        status: 'Connection timed out',
      ),
    );

    expect(presentation.label, 'Timed out');
  });

  test('historyStatusPresentationForEntry keeps completed status', () {
    final presentation = historyStatusPresentationForEntry(
      entry(status: 'completed'),
    );

    expect(presentation.label, 'Completed');
  });
}
