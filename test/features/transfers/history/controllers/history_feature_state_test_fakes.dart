part of 'history_feature_state_test.dart';

class _FakeHistoryService extends Fake implements HistoryService {
  List<TransferHistoryTableData> nextHistory = [];
  final List<int> historyLimits = [];
  int clearCalls = 0;
  bool failClear = false;
  final Set<String> failDeleteIds = {};
  final List<String> deletedIds = [];

  @override
  void onInit() {}

  @override
  void onClose() {}

  @override
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async {
    historyLimits.add(limit);
    return nextHistory;
  }

  /// Rows that exist in the database but are not in the loaded window.
  final Map<String, TransferHistoryTableData> storedOnly = {};

  @override
  Future<TransferHistoryTableData?> getEntry(String id) async => storedOnly[id];

  @override
  Future<void> deleteEntry(String id) async {
    if (failDeleteIds.contains(id)) throw StateError('db offline');
    deletedIds.add(id);
  }

  @override
  Future<void> clearHistory() async {
    clearCalls += 1;
    if (failClear) {
      throw StateError('db offline');
    }
  }
}
