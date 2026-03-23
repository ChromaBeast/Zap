import 'package:get/get.dart';
import 'package:drift/drift.dart';
import 'package:unishare_app/core/database/database.dart';

class HistoryService extends GetxService {
  // Fix #4: make nullable so we can detect uninitialized state instead of
  // throwing an opaque LateInitializationError.
  AppDatabase? _db;

  HistoryService({AppDatabase? db}) : _db = db;

  Future<AppDatabase> _ensureDatabase() async {
    final db = _db ??= AppDatabase();
    if (!Get.isRegistered<AppDatabase>()) {
      Get.put<AppDatabase>(db, permanent: true);
    }
    return db;
  }

  Future<HistoryService> init([AppDatabase? db]) async {
    _db = db ?? _db ?? AppDatabase();
    await _ensureDatabase();
    return this;
  }

  /// Get history entries sorted by timestamp descending, with optional pagination limit
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async {
    final db = await _ensureDatabase();
    return (db.select(db.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .get();
  }

  /// Add a new history entry
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    final db = await _ensureDatabase();
    await db.into(db.transferHistoryTable).insert(entry);
  }

  Future<void> deleteEntry(String id) async {
    final db = await _ensureDatabase();
    await (db.delete(db.transferHistoryTable)
          ..where((tbl) => tbl.id.equals(id)))
        .go();
  }

  /// Clear all history
  Future<void> clearHistory() async {
    final db = await _ensureDatabase();
    await db.delete(db.transferHistoryTable).go();
  }
}

