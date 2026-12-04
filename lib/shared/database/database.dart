import 'package:drift/drift.dart';
import 'package:zap/shared/database/connection/connection.dart' as impl;
import 'package:zap/shared/database/history_status_migration.dart';
import 'package:zap/shared/database/tables/friend_tables.dart';
import 'package:zap/shared/database/tables/notification_tables.dart';

part 'database.g.dart';

@TableIndex.sql('CREATE INDEX IF NOT EXISTS transfer_history_timestamp_idx '
    'ON transfer_history_table (timestamp DESC)')
@TableIndex.sql(
    'CREATE INDEX IF NOT EXISTS transfer_history_status_timestamp_idx '
    'ON transfer_history_table (status, timestamp)')
class TransferHistoryTable extends Table {
  TextColumn get id => text()();
  TextColumn get fileName => text()();
  IntColumn get fileSize => integer()();
  TextColumn get userOrDeviceName => text()();
  BoolColumn get isSender => boolean()();
  DateTimeColumn get timestamp => dateTime()();
  // Canonical TransferOutcome token ('completed', 'skipped', 'failed', ...).
  TextColumn get status => text()();
  TextColumn get filePath => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(tables: [TransferHistoryTable, FriendsTable, SystemNoticesTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? impl.openConnection());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            // Add friends tables in version 2
            await m.createTable(friendsTable);
          }
          if (from < 3) {
            // Drop the old unused local friend-request cache table.
            await customStatement('DROP TABLE IF EXISTS friend_requests_table');
          }
          if (from < 4) {
            // Create LAN discovery cache table for persisted endpoints.
            await customStatement('''
              CREATE TABLE IF NOT EXISTS lan_discovery_cache_table (
                cache_key TEXT PRIMARY KEY,
                service_name TEXT NOT NULL,
                host TEXT NOT NULL,
                port INTEGER NOT NULL,
                device_id TEXT NOT NULL,
                owner_uid TEXT NOT NULL,
                version INTEGER NOT NULL DEFAULT 1,
                display_name TEXT,
                discovered_at INTEGER NOT NULL,
                last_seen_at INTEGER
              )
            ''');
          }
          if (from < 5) {
            await m.createTable(systemNoticesTable);
          }
          if (from < 6) {
            // Legacy builds wrote mixed-case / alternate status spellings.
            await normalizeHistoryStatuses(this, transferHistoryTable);
          }
          if (from < 7) {
            // History watches sort by timestamp; terminal watches filter on
            // status first.
            await m.createIndex(transferHistoryTimestampIdx);
            await m.createIndex(transferHistoryStatusTimestampIdx);
          }
        },
      );

  /// Empties every local table, so the next account on this device starts
  /// with no history, friends or notices from the last one.
  Future<void> clearAll() => transaction(() async {
        for (final table in allTables) {
          await delete(table).go();
        }
        // Only databases upgraded from version 3 have this cache table.
        final legacyCache = await customSelect(
          "SELECT name FROM sqlite_master WHERE type = 'table' "
          "AND name = 'lan_discovery_cache_table'",
        ).get();
        if (legacyCache.isNotEmpty) {
          await customStatement('DELETE FROM lan_discovery_cache_table');
        }
      });
}
