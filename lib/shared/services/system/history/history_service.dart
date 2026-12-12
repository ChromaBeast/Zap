import 'dart:async';

import 'package:zap/shared/state/zap.dart';
import 'package:drift/drift.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:zap/shared/services/system/review/review_prompt.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';

part 'history_service_crypto.dart';

class HistoryService extends AppResource {
  AppDatabase? _db;
  final SensitiveDataCipherService _cipher;
  bool _historyProtectionMigrationCompleted = false;
  final Map<String, _HistoryRowCacheEntry> _decryptedRowCache = {};

  /// Grows with the largest page watched so paging deeper into history does
  /// not re-decrypt every row on each table change.
  int _decryptedRowCacheCapacity = 200;

  HistoryService({
    AppDatabase? db,
    SensitiveDataCipherService? cipher,
  })  : _db = db,
        _cipher = cipher ??
            (Zap.isRegistered<SensitiveDataCipherService>()
                ? Zap.find<SensitiveDataCipherService>()
                : SensitiveDataCipherService());

  Future<AppDatabase> _ensureDatabase() async {
    final existing = _db;
    if (existing != null) {
      if (!Zap.isRegistered<AppDatabase>()) {
        Zap.put<AppDatabase>(existing, permanent: true);
      }
      await _migrateSensitiveHistoryRows(existing);
      return existing;
    }

    if (Zap.isRegistered<AppDatabase>()) {
      final shared = Zap.find<AppDatabase>();
      _db = shared;
      await _migrateSensitiveHistoryRows(shared);
      return shared;
    }

    final created = AppDatabase();
    _db = created;
    Zap.put<AppDatabase>(created, permanent: true);
    await _migrateSensitiveHistoryRows(created);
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
    final rows = await (db.select(db.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .get();
    return _decryptRows(rows);
  }

  /// One entry by id (decrypted), or null when it no longer exists. Lets
  /// callers act on rows outside any loaded window.
  Future<TransferHistoryTableData?> getEntry(String id) async {
    final db = await _ensureDatabase();
    final row = await (db.select(db.transferHistoryTable)
          ..where((t) => t.id.equals(id))
          ..limit(1))
        .getSingleOrNull();
    if (row == null) return null;
    return _decryptCachedRow(row);
  }

  Stream<List<TransferHistoryTableData>> watchHistory({int limit = 50}) async* {
    final db = await _ensureDatabase();
    yield* (db.select(db.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .watch()
        .asyncMap(_decryptRows);
  }

  Stream<List<TransferHistoryTableData>> watchTerminalHistory(
      {int limit = 50}) async* {
    final db = await _ensureDatabase();
    yield* (db.select(db.transferHistoryTable)
          ..where((tbl) => tbl.status.isIn(terminalTransferOutcomeTokens))
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .watch()
        .asyncMap(_decryptRows);
  }

  /// Add a new history entry
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    final db = await _ensureDatabase();
    await db.into(db.transferHistoryTable).insertOnConflictUpdate(
          await _protectCompanion(entry),
        );
    if (entry.status.present &&
        entry.id.present &&
        canonicalTransferStatus(entry.status.value) ==
            TransferOutcome.completed.token) {
      // Not awaited: the rating prompt must never hold up saving history.
      unawaited(ReviewPrompt.instance.recordSuccess(entry.id.value));
    }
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
