import 'package:drift/drift.dart';

/// Table for storing local system notices and inbox messages (failures, completions, requests).
class SystemNoticesTable extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get message => text()();
  DateTimeColumn get timestamp => dateTime()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  TextColumn get type =>
      text()(); // 'friend_request', 'transfer_failed', 'transfer_completed', 'info'
  TextColumn get metadata =>
      text().nullable()(); // JSON encoded payload for action handling

  @override
  Set<Column> get primaryKey => {id};
}
