import 'package:drift/native.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/notification/notification_service.dart';
import 'package:zap/shared/state/zap.dart';

void main() {
  late AppDatabase database;
  late SystemNoticeService service;
  setUp(() async {
    Zap.testMode = true;
    database = AppDatabase(NativeDatabase.memory());
    service = await SystemNoticeService(db: database).init();
  });
  tearDown(() async {
    await database.close();
    await Zap.reset();
  });

  test(
      'notice lifecycle updates unread counts and preserves newest-first order',
      () async {
    expect(await service.watchUnreadCount().first, 0);
    await service.addNotice(
        title: 'First',
        message: 'Request',
        type: 'friend',
        metadata: 'request');
    await database
        .update(database.systemNoticesTable)
        .write(SystemNoticesTableCompanion(timestamp: Value(DateTime(2020))));
    await service.addNotice(
        title: 'Second', message: 'Complete', type: 'transfer');
    final notices = await service.watchNotices().first;
    expect(notices.map((notice) => notice.title), ['Second', 'First']);
    expect(await service.watchUnreadCount().first, 2);
    await service.markAsRead(notices.first.id);
    expect(await service.watchUnreadCount().first, 1);
    await service.markAllAsRead();
    expect(await service.watchUnreadCount().first, 0);
    expect(
        (await service.getNotices()).every((notice) => notice.isRead), isTrue);
  });

  test('metadata cache retains a key until its last matching notice is deleted',
      () async {
    for (var i = 0; i < 2; i++) {
      await service.addNotice(
          title: 'Request $i',
          message: 'Pending',
          type: 'friend',
          metadata: 'same-request');
    }
    expect(await service.noticeExists('friend', 'same-request'), isTrue);
    final rows = await service.getNotices();
    await service.deleteNotice(rows.first.id);
    expect(await service.noticeExists('friend', 'same-request'), isTrue);
    await service.deleteNotice(rows.last.id);
    expect(await service.noticeExists('friend', 'same-request'), isFalse);
    await service.deleteNotice('missing');
    expect(await service.getNotices(), isEmpty);
  });

  test('cache rehydrates persisted records and clearing invalidates all keys',
      () async {
    await service.addNotice(
        title: 'Saved',
        message: 'Pending',
        type: 'friend',
        metadata: 'persisted');
    service = await SystemNoticeService().init(database);
    expect(await service.noticeExists('friend', 'persisted'), isTrue);
    await service.clearAll();
    expect(await service.noticeExists('friend', 'persisted'), isFalse);
    expect(await service.getNotices(), isEmpty);
  });
}
