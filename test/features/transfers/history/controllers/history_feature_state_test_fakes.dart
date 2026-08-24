part of 'history_feature_state_test.dart';

class _FakeHistoryService extends Fake implements HistoryService {
  List<TransferHistoryTableData> nextHistory = [];
  final List<int> historyLimits = [];
  int clearCalls = 0;
  bool failClear = false;

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async {
    historyLimits.add(limit);
    return nextHistory;
  }

  @override
  Future<void> clearHistory() async {
    clearCalls += 1;
    if (failClear) {
      throw StateError('db offline');
    }
  }
}
