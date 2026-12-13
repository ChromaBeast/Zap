import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';

void main() {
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
