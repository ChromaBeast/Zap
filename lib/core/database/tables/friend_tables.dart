import 'package:drift/drift.dart';

/// Table for storing accepted friendships
class FriendsTable extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get friendUserId => text()();
  TextColumn get friendEmail => text()();
  TextColumn get friendDisplayName => text()();
  DateTimeColumn get addedAt => dateTime()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
