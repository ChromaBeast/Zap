import 'package:drift/drift.dart';

class LanDiscoveryCacheTable extends Table {
  TextColumn get cacheKey => text()();
  TextColumn get serviceName => text().withLength(min: 1, max: 256)();
  TextColumn get host => text().withLength(min: 1, max: 256)();
  IntColumn get port => integer()();
  TextColumn get deviceId => text()();
  TextColumn get ownerUid => text()();
  IntColumn get version => integer().withDefault(const Constant(1))();
  TextColumn get displayName => text().nullable()();
  DateTimeColumn get discoveredAt => dateTime()();
  DateTimeColumn get lastSeenAt => dateTime().nullable()();

  @override
  Set<Column> get primaryKey => {cacheKey};
}
