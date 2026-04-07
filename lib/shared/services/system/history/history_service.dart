import 'package:get/get.dart';
import 'package:drift/drift.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

class HistoryService extends GetxService {
  // Fix #4: make nullable so we can detect uninitialized state instead of
  // throwing an opaque LateInitializationError.
  AppDatabase? _db;

  HistoryService({AppDatabase? db}) : _db = db;

  Future<AppDatabase> _ensureDatabase() async {
    final existing = _db;
    if (existing != null) {
      if (!Get.isRegistered<AppDatabase>()) {
        Get.put<AppDatabase>(existing, permanent: true);
      }
      return existing;
    }

    if (Get.isRegistered<AppDatabase>()) {
      final shared = Get.find<AppDatabase>();
      _db = shared;
      return shared;
    }

    final created = AppDatabase();
    _db = created;
    Get.put<AppDatabase>(created, permanent: true);
    return created;
  }

  Future<HistoryService> init([AppDatabase? db]) async {
    if (db != null) {
      _db = db;
    }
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

  Stream<List<TransferHistoryTableData>> watchHistory({int limit = 50}) async* {
    final db = await _ensureDatabase();
    yield* (db.select(db.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .watch();
  }

  Stream<List<TransferHistoryTableData>> watchTerminalHistory(
      {int limit = 50}) async* {
    yield* watchHistory(limit: limit).map(
      (entries) => entries
          .where((entry) => TransferStringUtils.isTerminalStatus(entry.status))
          .toList(growable: false),
    );
  }

  /// Add a new history entry
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    final db = await _ensureDatabase();
    await db.into(db.transferHistoryTable).insertOnConflictUpdate(entry);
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
