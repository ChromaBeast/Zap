import 'dart:async';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/database/database.dart';

/// Manages system notifications (e.g. incoming friend requests, transfer completions/failures).
class SystemNoticeService extends AppResource {
  AppDatabase? _db;
  final Set<String> _noticeExistsCache = {};
  bool _cacheInitialized = false;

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

  Future<void> _ensureCacheInitialized() async {
    if (_cacheInitialized) return;
    final db = await _ensureDatabase();
    final list = await db.select(db.systemNoticesTable).get();
    for (final row in list) {
      if (row.metadata != null) {
        _noticeExistsCache.add('${row.type}_${row.metadata}');
      }
    }
    _cacheInitialized = true;
  }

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
    final countAmount = db.systemNoticesTable.id.count();
    final query = db.selectOnly(db.systemNoticesTable)
      ..addColumns([countAmount])
      ..where(db.systemNoticesTable.isRead.equals(false));
    yield* query.watch().map((rows) {
      if (rows.isEmpty) return 0;
      return rows.first.read(countAmount) ?? 0;
    });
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
    await _ensureCacheInitialized();
    return _noticeExistsCache.contains('${type}_$metadata');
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
    if (metadata != null) {
      await _ensureCacheInitialized();
      _noticeExistsCache.add('${type}_$metadata');
    }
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
    _cacheInitialized = false;
    _noticeExistsCache.clear();
    await (db.delete(db.systemNoticesTable)..where((tbl) => tbl.id.equals(id))).go();
  }

  /// Clear all notices.
  Future<void> clearAll() async {
    final db = await _ensureDatabase();
    _noticeExistsCache.clear();
    _cacheInitialized = true;
    await db.delete(db.systemNoticesTable).go();
  }
}
