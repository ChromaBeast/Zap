import 'dart:async';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/database/database.dart';

/// Manages system notifications (e.g. incoming friend requests, transfer completions/failures).
class SystemNoticeService extends AppResource {
  AppDatabase? _db;

  SystemNoticeService({AppDatabase? db}) : _db = db;

  Future<AppDatabase> _ensureDatabase() async {
    final existing = _db;
    if (existing != null) {
      return existing;
    }
    if (Zap.isRegistered<AppDatabase>()) {
      final shared = Zap.find<AppDatabase>();
      _db = shared;
      return shared;
    }
    final created = AppDatabase();
    _db = created;
    Zap.put<AppDatabase>(created, permanent: true);
    return created;
  }

  /// Initialize the notification service.
  Future<SystemNoticeService> init([AppDatabase? db]) async {
    if (db != null) {
      _db = db;
    }
    await _ensureDatabase();
    return this;
  }

  static SystemNoticeService get to => Zap.find<SystemNoticeService>();

  /// Watch all system notices, sorted newest first.
  Stream<List<SystemNoticesTableData>> watchNotices() async* {
    final db = await _ensureDatabase();
    yield* (db.select(db.systemNoticesTable)
          ..orderBy([
            (t) => OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ]))
        .watch();
  }

  /// Watch only the count of unread notices.
  Stream<int> watchUnreadCount() async* {
    final db = await _ensureDatabase();
    final query = db.select(db.systemNoticesTable)
      ..where((tbl) => tbl.isRead.equals(false));
    yield* query.watch().map((list) => list.length);
  }

  /// Get all notices.
  Future<List<SystemNoticesTableData>> getNotices() async {
    final db = await _ensureDatabase();
    return (db.select(db.systemNoticesTable)
          ..orderBy([
            (t) => OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ]))
        .get();
  }

  /// Check if a notice exists by type and metadata.
  Future<bool> noticeExists(String type, String metadata) async {
    final db = await _ensureDatabase();
    final query = db.select(db.systemNoticesTable)
      ..where((tbl) => tbl.type.equals(type) & tbl.metadata.equals(metadata));
    final list = await query.get();
    return list.isNotEmpty;
  }

  /// Add a notice.
  Future<void> addNotice({
    required String title,
    required String message,
    required String type,
    String? metadata,
  }) async {
    final db = await _ensureDatabase();
    final id = const Uuid().v4();
    await db.into(db.systemNoticesTable).insertOnConflictUpdate(
          SystemNoticesTableCompanion.insert(
            id: id,
            title: title,
            message: message,
            timestamp: DateTime.now(),
            isRead: const Value(false),
            type: type,
            metadata: Value(metadata),
          ),
        );
  }

  /// Mark a notice as read.
  Future<void> markAsRead(String id) async {
    final db = await _ensureDatabase();
    await (db.update(db.systemNoticesTable)..where((tbl) => tbl.id.equals(id))).write(
      const SystemNoticesTableCompanion(
        isRead: Value(true),
      ),
    );
  }

  /// Mark all notices as read.
  Future<void> markAllAsRead() async {
    final db = await _ensureDatabase();
    await db.update(db.systemNoticesTable).write(
      const SystemNoticesTableCompanion(
        isRead: Value(true),
      ),
    );
  }

  /// Delete a notice by ID.
  Future<void> deleteNotice(String id) async {
    final db = await _ensureDatabase();
    await (db.delete(db.systemNoticesTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Clear all notices.
  Future<void> clearAll() async {
    final db = await _ensureDatabase();
    await db.delete(db.systemNoticesTable).go();
  }
}
