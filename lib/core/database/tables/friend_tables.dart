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

/// Table for storing friend requests (pending, accepted, rejected)
class FriendRequestsTable extends Table {
  TextColumn get id => text()();
  TextColumn get fromUserId => text()();
  TextColumn get fromEmail => text()();
  TextColumn get fromDisplayName => text()();
  TextColumn get toUserId => text()();
  TextColumn get status =>
      text()(); // 'pending', 'accepted', 'rejected', 'cancelled'
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}
