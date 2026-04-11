import 'package:get/get.dart' hide Value;
import 'package:drift/drift.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/utils/transfer_string_utils.dart';

class HistoryService extends GetxService {
  // Fix #4: make nullable so we can detect uninitialized state instead of
  // throwing an opaque LateInitializationError.
  AppDatabase? _db;
  final SensitiveDataCipherService _cipher;
  bool _historyProtectionMigrationCompleted = false;

  HistoryService({
    AppDatabase? db,
    SensitiveDataCipherService? cipher,
  })  : _db = db,
        _cipher = cipher ??
            (Get.isRegistered<SensitiveDataCipherService>()
                ? Get.find<SensitiveDataCipherService>()
                : SensitiveDataCipherService());

  Future<AppDatabase> _ensureDatabase() async {
    final existing = _db;
    if (existing != null) {
      if (!Get.isRegistered<AppDatabase>()) {
        Get.put<AppDatabase>(existing, permanent: true);
      }
      await _migrateSensitiveHistoryRows(existing);
      return existing;
    }

    if (Get.isRegistered<AppDatabase>()) {
      final shared = Get.find<AppDatabase>();
      _db = shared;
      await _migrateSensitiveHistoryRows(shared);
      return shared;
    }

    final created = AppDatabase();
    _db = created;
    Get.put<AppDatabase>(created, permanent: true);
    await _migrateSensitiveHistoryRows(created);
    return created;
  }

  Future<HistoryService> init([AppDatabase? db]) async {
    if (db != null) {
      _db = db;
    }
    await _migrateSensitiveHistoryRows(await _ensureDatabase());
    return this;
  }

  /// Get history entries sorted by timestamp descending, with optional pagination limit
  Future<List<TransferHistoryTableData>> getHistory({int limit = 50}) async {
    final db = await _ensureDatabase();
    await _migrateSensitiveHistoryRows(db);
    final rows = await (db.select(db.transferHistoryTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ])
          ..limit(limit))
        .get();
    return _decryptRows(rows);
  }

  Stream<List<TransferHistoryTableData>> watchHistory({int limit = 50}) async* {
    final db = await _ensureDatabase();
    await _migrateSensitiveHistoryRows(db);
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
    yield* watchHistory(limit: limit).map(
      (entries) => entries
          .where((entry) => TransferStringUtils.isTerminalStatus(entry.status))
          .toList(growable: false),
    );
  }

  /// Add a new history entry
  Future<void> addEntry(TransferHistoryTableCompanion entry) async {
    final db = await _ensureDatabase();
    await _migrateSensitiveHistoryRows(db);
    await db.into(db.transferHistoryTable).insertOnConflictUpdate(
          await _protectCompanion(entry),
        );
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

  Future<void> _migrateSensitiveHistoryRows(AppDatabase db) async {
    if (_historyProtectionMigrationCompleted) return;
    _historyProtectionMigrationCompleted = true;
    final rows = await db.select(db.transferHistoryTable).get();
    final updates = <TransferHistoryTableData>[];
    for (final row in rows) {
      final nextRow = await _protectRowIfNeeded(row);
      if (nextRow != row) {
        updates.add(nextRow);
      }
    }
    if (updates.isEmpty) return;
    await db.batch((batch) {
      batch.replaceAll(db.transferHistoryTable, updates);
    });
  }

  Future<List<TransferHistoryTableData>> _decryptRows(
    List<TransferHistoryTableData> rows,
  ) {
    return Future.wait(rows.map(_decryptRow));
  }

  Future<TransferHistoryTableData> _decryptRow(
    TransferHistoryTableData row,
  ) async {
    return row.copyWith(
      fileName: await _cipher.decryptString(row.fileName),
      userOrDeviceName:
          await _cipher.decryptString(row.userOrDeviceName),
      filePath: Value<String?>(
        row.filePath == null
            ? null
            : await _cipher.decryptString(row.filePath!),
      ),
    );
  }

  Future<TransferHistoryTableData> _protectRowIfNeeded(
    TransferHistoryTableData row,
  ) async {
    final nextFileName = row.fileName.isEmpty ||
            _cipher.isEncryptedString(row.fileName)
        ? row.fileName
        : await _cipher.encryptString(row.fileName);
    final nextUserOrDeviceName = row.userOrDeviceName.isEmpty ||
            _cipher.isEncryptedString(row.userOrDeviceName)
        ? row.userOrDeviceName
        : await _cipher.encryptString(row.userOrDeviceName);
    final nextFilePath = row.filePath == null ||
            row.filePath!.isEmpty ||
            _cipher.isEncryptedString(row.filePath!)
        ? row.filePath
        : await _cipher.encryptString(row.filePath!);
    if (nextFileName == row.fileName &&
        nextUserOrDeviceName == row.userOrDeviceName &&
        nextFilePath == row.filePath) {
      return row;
    }
    return row.copyWith(
      fileName: nextFileName,
      userOrDeviceName: nextUserOrDeviceName,
      filePath: Value<String?>(nextFilePath),
    );
  }

  Future<TransferHistoryTableCompanion> _protectCompanion(
    TransferHistoryTableCompanion entry,
  ) async {
    final fileName = entry.fileName.present
        ? await _cipher.encryptString(entry.fileName.value)
        : null;
    final userOrDeviceName = entry.userOrDeviceName.present
        ? await _cipher.encryptString(entry.userOrDeviceName.value)
        : null;
    final filePath = entry.filePath.present && entry.filePath.value != null
        ? await _cipher.encryptString(entry.filePath.value!)
        : null;
    return TransferHistoryTableCompanion(
      id: entry.id,
      fileName: fileName == null ? entry.fileName : Value(fileName),
      fileSize: entry.fileSize,
      userOrDeviceName: userOrDeviceName == null
          ? entry.userOrDeviceName
          : Value(userOrDeviceName),
      isSender: entry.isSender,
      timestamp: entry.timestamp,
      status: entry.status,
      filePath: entry.filePath.present
          ? Value<String?>(filePath)
          : entry.filePath,
    );
  }
}
