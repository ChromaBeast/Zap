import 'package:drift/drift.dart';
import 'package:unishare_app/core/database/connection/connection.dart' as impl;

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

@DriftDatabase(tables: [TransferHistoryTable])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(impl.openConnection());

  @override
  int get schemaVersion => 1;
}
