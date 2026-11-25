part of 'history_service.dart';

class _HistoryRowCacheEntry {
  const _HistoryRowCacheEntry(this.source, this.value);

  final TransferHistoryTableData source;
  final Future<TransferHistoryTableData> value;
}

extension HistoryServiceCrypto on HistoryService {
  Future<void> _migrateSensitiveHistoryRows(AppDatabase db) async {
    if (_historyProtectionMigrationCompleted) return;
    _historyProtectionMigrationCompleted = true;
    final rows = await (db.select(db.transferHistoryTable)
          ..where((tbl) =>
              tbl.fileName.like('enc:v1:%').not() |
              tbl.userOrDeviceName.like('enc:v1:%').not()))
        .get();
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
    if (rows.length + 50 > _decryptedRowCacheCapacity) {
      _decryptedRowCacheCapacity = rows.length + 50;
    }
    return Future.wait(rows.map(_decryptCachedRow));
  }

  Future<TransferHistoryTableData> _decryptCachedRow(
    TransferHistoryTableData row,
  ) async {
    final cached = _decryptedRowCache[row.id];
    if (cached != null && cached.source == row) return cached.value;

    final value = _decryptRow(row);
    final entry = _HistoryRowCacheEntry(row, value);
    _decryptedRowCache[row.id] = entry;
    if (_decryptedRowCache.length > _decryptedRowCacheCapacity) {
      _decryptedRowCache.remove(_decryptedRowCache.keys.first);
    }
    try {
      return await value;
    } catch (_) {
      if (identical(_decryptedRowCache[row.id], entry)) {
        _decryptedRowCache.remove(row.id);
      }
      rethrow;
    }
  }

  Future<TransferHistoryTableData> _decryptRow(
    TransferHistoryTableData row,
  ) async {
    return row.copyWith(
      fileName: await _cipher.decryptString(row.fileName),
      userOrDeviceName: await _cipher.decryptString(row.userOrDeviceName),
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
    var nextFileName = row.fileName;
    if (row.fileName.isNotEmpty && !_cipher.isEncryptedString(row.fileName)) {
      final encryptedFileName = await _cipher.encryptString(row.fileName);
      nextFileName = encryptedFileName.value ?? row.fileName;
    }

    var nextUserOrDeviceName = row.userOrDeviceName;
    if (row.userOrDeviceName.isNotEmpty &&
        !_cipher.isEncryptedString(row.userOrDeviceName)) {
      final encryptedUserOrDeviceName =
          await _cipher.encryptString(row.userOrDeviceName);
      nextUserOrDeviceName =
          encryptedUserOrDeviceName.value ?? row.userOrDeviceName;
    }

    var nextFilePath = row.filePath;
    if (row.filePath != null &&
        row.filePath!.isNotEmpty &&
        !_cipher.isEncryptedString(row.filePath!)) {
      final encryptedFilePath = await _cipher.encryptString(row.filePath!);
      nextFilePath = encryptedFilePath.value ?? row.filePath;
    }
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
    Future<String> encryptForPersistence(String value) async {
      final encrypted = await _cipher.encryptString(value);
      if (!encrypted.ok || encrypted.value == null) {
        throw StateError(
          'Sensitive history persistence unavailable: ${encrypted.errorCode ?? 'unknown'}',
        );
      }
      return encrypted.value!;
    }

    final fileName = entry.fileName.present
        ? await encryptForPersistence(entry.fileName.value)
        : null;
    final userOrDeviceName = entry.userOrDeviceName.present
        ? await encryptForPersistence(entry.userOrDeviceName.value)
        : null;
    final filePath = entry.filePath.present && entry.filePath.value != null
        ? await encryptForPersistence(entry.filePath.value!)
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
      // Store canonical outcome tokens so SQL filters see one spelling.
      status: entry.status.present
          ? Value(canonicalTransferStatus(entry.status.value))
          : entry.status,
      filePath:
          entry.filePath.present ? Value<String?>(filePath) : entry.filePath,
    );
  }
}
