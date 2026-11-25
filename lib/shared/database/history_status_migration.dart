import 'package:drift/drift.dart';
import 'package:zap/shared/models/transfer_outcome.dart';

/// Rewrites every history `status` value to its canonical outcome token
/// (`Completed` -> `completed`, `timeout` -> `timedout`, `Rejected` ->
/// `rejected`, ...). Unrecognised values are left untouched. The status
/// column is stored in plain text, so this runs directly in SQL.
///
/// Returns the number of distinct legacy values rewritten.
Future<int> normalizeHistoryStatuses(
  DatabaseConnectionUser db,
  TableInfo<Table, dynamic> historyTable,
) async {
  final tableName = historyTable.actualTableName;
  final rows =
      await db.customSelect('SELECT DISTINCT status FROM $tableName').get();
  var rewritten = 0;
  for (final row in rows) {
    final raw = row.read<String>('status');
    final canonical = canonicalTransferStatus(raw);
    if (canonical == raw) continue;
    await db.customUpdate(
      'UPDATE $tableName SET status = ? WHERE status = ?',
      variables: [Variable<String>(canonical), Variable<String>(raw)],
      updates: {historyTable},
    );
    rewritten += 1;
  }
  return rewritten;
}
