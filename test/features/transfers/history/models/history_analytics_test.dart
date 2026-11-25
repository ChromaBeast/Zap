import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/database/database.dart';

void main() {
  TransferHistoryTableData entry(String id, String status) {
    return TransferHistoryTableData(
      id: id,
      fileName: '$id.txt',
      fileSize: 10,
      userOrDeviceName: 'Peer',
      isSender: true,
      timestamp: DateTime.now(),
      status: status,
    );
  }

  test('stats count skipped as success and every failure spelling', () {
    final stats = HistoryAnalyticsSnapshot.fromEntries([
      entry('ok', 'completed'),
      entry('legacy', 'Completed'),
      entry('skip', 'skipped'),
      entry('fail', 'failed'),
      entry('cancel', 'cancelled'),
      entry('timeout', 'timeout'),
      entry('reject', 'Rejected'),
      entry('pending', 'pending'),
    ]);

    expect(stats.total, 8);
    expect(stats.successCount, 3);
    expect(stats.failureCount, 4);
  });

  test('HistoryFilterState.isActive tracks any narrowing filter', () {
    expect(const HistoryFilterState().isActive, isFalse);
    expect(
      const HistoryFilterState(status: HistoryStatusFilter.failed).isActive,
      isTrue,
    );
    expect(const HistoryFilterState(route: 'relay').isActive, isTrue);
    expect(HistoryFilterState(from: DateTime(2026)).isActive, isTrue);
  });
}
