import 'package:get/get.dart';
import 'package:drift/drift.dart';
import 'package:unishare_app/core/database/database.dart';

class HistoryService extends GetxService {
  late AppDatabase _db;

  Future<HistoryService> init() async {
    _db = AppDatabase();
    // Register database with GetX so other services can access it
    Get.put<AppDatabase>(_db, permanent: true);
    return this;
  }

  /// Get all history entries sorted by timestamp descending
  Future<List<TransferHistoryTableData>> getHistory() async {
    return (_db.select(_db.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ]))
        .get();
  }

  /// Add a new history entry
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    await _db.into(_db.transferHistoryTable).insert(entry);
  }

  /// Clear all history
  Future<void> clearHistory() async {
    await _db.delete(_db.transferHistoryTable).go();
  }
}
