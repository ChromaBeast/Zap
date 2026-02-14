import 'package:drift/drift.dart';
import 'package:unishare_app/core/database/connection/connection.dart' as impl;
import 'package:unishare_app/core/database/tables/friend_tables.dart';

part 'database.g.dart';

class TransferHistoryTable extends Table {
  TextColumn get id => text()();
  TextColumn get fileName => text()();
  IntColumn get fileSize => integer()();
  TextColumn get userOrDeviceName => text()();
  BoolColumn get isSender => boolean()();
  DateTimeColumn get timestamp => dateTime()();
  TextColumn get status => text()(); // 'completed', 'failed', 'cancelled'
  TextColumn get filePath => text().nullable()();
  
  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
    tables: [TransferHistoryTable, FriendsTable, FriendRequestsTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? e]) : super(e ?? impl.openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            // Add friends tables in version 2
            await m.createTable(friendsTable);
            await m.createTable(friendRequestsTable);
          }
        },
      );

  /// Verify that the database is properly initialized
  Future<bool> verifyInitialization() async {
    try {
      // Try to query the database to ensure it's accessible
      await customSelect('SELECT 1').get();
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Get the current schema version from the database
  Future<int> getCurrentSchemaVersion() async {
    try {
      final result = await customSelect('PRAGMA user_version').get();
      if (result.isNotEmpty) {
        return result.first.read<int>('user_version');
      }
      return 0;
    } catch (e) {
      return 0;
    }
  }
}
