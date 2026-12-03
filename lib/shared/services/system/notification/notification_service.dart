import 'dart:async';
import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';

/// Manages system notifications (e.g. incoming friend requests, transfer completions/failures).
class SystemNoticeService extends AppResource {
  AppDatabase? _db;
  final Map<String, Set<String>> _noticeIdsByKey = {};
  Future<void>? _cacheInitialization;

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
    final inFlight = _cacheInitialization;
    if (inFlight != null) return inFlight;
    final initialization = _loadNoticeCache();
    _cacheInitialization = initialization;
    try {
      await initialization;
    } catch (_) {
      if (identical(_cacheInitialization, initialization)) {
        _cacheInitialization = null;
      }
      rethrow;
    }
  }

  Future<void> _loadNoticeCache() async {
    final db = await _ensureDatabase();
    final list = await db.select(db.systemNoticesTable).get();
    final loaded = <String, Set<String>>{};
    for (final row in list) {
      if (row.metadata != null) {
        loaded
            .putIfAbsent(_cacheKey(row.type, row.metadata!), () => {})
            .add(row.id);
      }
    }
    _noticeIdsByKey
      ..clear()
      ..addAll(loaded);
  }

  String _cacheKey(String type, String metadata) => '$type\u0000$metadata';

  void _rememberNotice(String id, String type, String? metadata) {
    if (metadata == null) return;
    _noticeIdsByKey.putIfAbsent(_cacheKey(type, metadata), () => {}).add(id);
  }

  void _forgetNotice(String id, String type, String? metadata) {
    if (metadata == null) return;
    final key = _cacheKey(type, metadata);
    final ids = _noticeIdsByKey[key];
    ids?.remove(id);
    if (ids?.isEmpty ?? false) _noticeIdsByKey.remove(key);
  }

  /// Watch all system notices, sorted newest first.
  Stream<List<SystemNoticesTableData>> watchNotices() async* {
    final db = await _ensureDatabase();
    yield* (db.select(db.systemNoticesTable)
          ..orderBy([
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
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
            (t) =>
                OrderingTerm(expression: t.timestamp, mode: OrderingMode.desc)
          ]))
        .get();
  }

  /// Check if a notice exists by type and metadata.
  Future<bool> noticeExists(String type, String metadata) async {
    await _ensureCacheInitialized();
    return _noticeIdsByKey.containsKey(_cacheKey(type, metadata));
  }

  final Set<String> _pendingNoticeKeys = {};

  /// Adds a notice unless one with the same [type] and [metadata] exists or is
  /// being added. The check and the reservation run with no await between
  /// them, so overlapping callers cannot both pass. Returns true if added.
  Future<bool> addNoticeIfAbsent({
    required String title,
    required String message,
    required String type,
    required String metadata,
  }) async {
    await _ensureCacheInitialized();
    final key = _cacheKey(type, metadata);
    if (_noticeIdsByKey.containsKey(key) || !_pendingNoticeKeys.add(key)) {
      return false;
    }
    try {
      await addNotice(
        title: title,
        message: message,
        type: type,
        metadata: metadata,
      );
      return true;
    } finally {
      _pendingNoticeKeys.remove(key);
    }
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
    if (metadata != null) await _ensureCacheInitialized();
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
    _rememberNotice(id, type, metadata);
  }

  /// Mark a notice as read.
  Future<void> markAsRead(String id) async {
    final db = await _ensureDatabase();
    await (db.update(db.systemNoticesTable)..where((tbl) => tbl.id.equals(id)))
        .write(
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
    await _ensureCacheInitialized();
    final notice = await (db.select(db.systemNoticesTable)
          ..where((tbl) => tbl.id.equals(id)))
        .getSingleOrNull();
    await (db.delete(db.systemNoticesTable)..where((tbl) => tbl.id.equals(id)))
        .go();
    if (notice != null) {
      _forgetNotice(id, notice.type, notice.metadata);
    }
  }

  /// Clear all notices.
  Future<void> clearAll() async {
    final db = await _ensureDatabase();
    await _ensureCacheInitialized();
    await db.delete(db.systemNoticesTable).go();
    _noticeIdsByKey.clear();
  }
}
