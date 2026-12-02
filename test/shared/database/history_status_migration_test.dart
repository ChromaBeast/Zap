import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/database/history_status_migration.dart';

void main() {
  TransferHistoryTableCompanion row(String id, String status) {
    return TransferHistoryTableCompanion.insert(
      id: id,
      fileName: '$id.txt',
      fileSize: 1,
      userOrDeviceName: 'Peer',
      isSender: true,
      timestamp: DateTime(2026, 11, 1),
      status: status,
    );
  }

  const legacy = {
    'a': 'Completed',
    'b': 'completed',
    'c': 'timeout',
    'd': 'Rejected',
    'e': 'Skipped',
    'f': 'Failed (send)',
    'g': 'pending',
    'h': 'Cancelled',
  };
  const expected = {
    'a': 'completed',
    'b': 'completed',
    'c': 'timedout',
    'd': 'rejected',
    'e': 'skipped',
    'f': 'failed',
    'g': 'pending',
    'h': 'cancelled',
  };

  Future<Map<String, String>> statuses(AppDatabase db) async {
    final rows = await db.select(db.transferHistoryTable).get();
    return {for (final r in rows) r.id: r.status};
  }

  test('normalizeHistoryStatuses rewrites legacy spellings only', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    for (final entry in legacy.entries) {
      await db
          .into(db.transferHistoryTable)
          .insert(row(entry.key, entry.value));
    }

    final rewritten =
        await normalizeHistoryStatuses(db, db.transferHistoryTable);

    expect(await statuses(db), expected);
    // Completed, timeout, Rejected, Skipped, Failed (send), Cancelled.
    expect(rewritten, 6);
    expect(await normalizeHistoryStatuses(db, db.transferHistoryTable), 0);
  });

  test('upgrading a v5 database normalizes stored statuses', () async {
    final dir = await Directory.systemTemp.createTemp('zap_history_v6');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    final v5 = AppDatabase(NativeDatabase(file));
    for (final entry in legacy.entries) {
      await v5
          .into(v5.transferHistoryTable)
          .insert(row(entry.key, entry.value));
    }
    // Roll the stored schema version back so the next open upgrades 5 -> 6.
    await v5.customStatement('PRAGMA user_version = 5');
    await v5.close();

    final v6 = AppDatabase(NativeDatabase(file));
    addTearDown(v6.close);
    expect(v6.schemaVersion, 7);
    expect(await statuses(v6), expected);
    final version = await v6.customSelect('PRAGMA user_version').getSingle();
    expect(version.read<int>('user_version'), 7);
  });

  test('upgrading a v6 database creates the history indexes', () async {
    final dir = await Directory.systemTemp.createTemp('zap_history_v7');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/app.sqlite');

    final v6 = AppDatabase(NativeDatabase(file));
    await v6.into(v6.transferHistoryTable).insert(row('a', 'completed'));
    await v6.customStatement('DROP INDEX transfer_history_timestamp_idx');
    await v6
        .customStatement('DROP INDEX transfer_history_status_timestamp_idx');
    await v6.customStatement('PRAGMA user_version = 6');
    await v6.close();

    final v7 = AppDatabase(NativeDatabase(file));
    addTearDown(v7.close);
    expect(await statuses(v7), {'a': 'completed'});
    expect(await indexNames(v7), containsAll(_historyIndexes));
    final plan = await v7
        .customSelect('EXPLAIN QUERY PLAN SELECT * FROM transfer_history_table '
            'ORDER BY timestamp DESC LIMIT 50')
        .get();
    expect(
        plan.map((r) => r.read<String>('detail')).join(' '), contains('INDEX'));
  });

  test('a fresh database has the history indexes', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(await indexNames(db), containsAll(_historyIndexes));
  });
}

const _historyIndexes = [
  'transfer_history_timestamp_idx',
  'transfer_history_status_timestamp_idx',
];

Future<Set<String>> indexNames(AppDatabase db) async {
  final rows = await db
      .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
      .get();
  return {for (final r in rows) r.read<String>('name')};
}
