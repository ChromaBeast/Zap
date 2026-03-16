import 'package:get/get.dart';
import 'package:drift/drift.dart';
import 'package:unishare_app/core/database/database.dart';

class HistoryService extends GetxService {
  // Fix #4: make nullable so we can detect uninitialized state instead of
  // throwing an opaque LateInitializationError.
  AppDatabase? _db;

  HistoryService({AppDatabase? db}) : _db = db;

  AppDatabase get _database {
    assert(
        _db != null, 'HistoryService: call init() before using the service.');
    return _db!;
  }

  Future<HistoryService> init([AppDatabase? db]) async {
    _db = db ?? AppDatabase();
    // Register database with GetX so other services can access it
    if (!Get.isRegistered<AppDatabase>()) {
      Get.put<AppDatabase>(_db!, permanent: true);
    }
    return this;
  }

  /// Get history entries sorted by timestamp descending, with optional pagination limit
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async {
    return (_database.select(_database.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .get();
  }

  /// Add a new history entry
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    await _database.into(_database.transferHistoryTable).insert(entry);
  }

  /// Clear all history
  Future<void> clearHistory() async {
    await _database.delete(_database.transferHistoryTable).go();
  }
}

