import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/services/history_service.dart';
import 'package:drift/drift.dart';

void main() {
  late AppDatabase db;
  late HistoryService service;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    service = HistoryService(db: db);
    await service.init(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('HistoryService - Task 7.1 - Basic Operations', () {
    test('service can be instantiated', () {
      expect(service, isA<HistoryService>());
    });

    test('addEntry adds transfer to database', () async {
      final now = DateTime.now();
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'test.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: now,
        status: 'completed',
        filePath: const Value('/path/to/test.txt'),
      ));

      final history = await service.getHistory();
      expect(history.length, 1);
      expect(history.first.fileName, 'test.txt');
      expect(history.first.fileSize, 1024);
      expect(history.first.userOrDeviceName, 'Device A');
      expect(history.first.isSender, true);
      expect(history.first.status, 'completed');
    });

    test('getHistory returns entries in descending order by timestamp', () async {
      final now = DateTime.now();
      
      // Add entries with different timestamps
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'first.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: now.subtract(const Duration(hours: 2)),
        status: 'completed',
      ));

      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '2',
        fileName: 'second.txt',
        fileSize: 2048,
        userOrDeviceName: 'Device B',
        isSender: false,
        timestamp: now.subtract(const Duration(hours: 1)),
        status: 'completed',
      ));

      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '3',
        fileName: 'third.txt',
        fileSize: 4096,
        userOrDeviceName: 'Device C',
        isSender: true,
        timestamp: now,
        status: 'completed',
      ));

      final history = await service.getHistory();
      expect(history.length, 3);
      
      // Verify descending order (most recent first)
      expect(history[0].fileName, 'third.txt');
      expect(history[1].fileName, 'second.txt');
      expect(history[2].fileName, 'first.txt');
    });

    test('getHistory returns empty list when no entries exist', () async {
      final history = await service.getHistory();
      expect(history, isEmpty);
    });
  });

  group('HistoryService - Task 7.1 - Edge Cases', () {
    test('addEntry handles large file sizes', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'large_file.zip',
        fileSize: 1073741824, // 1 GB
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      final history = await service.getHistory();
      expect(history.first.fileSize, 1073741824);
    });

    test('addEntry handles special characters in filename', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'file with spaces & special!@#.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      final history = await service.getHistory();
      expect(history.first.fileName, 'file with spaces & special!@#.txt');
    });

    test('addEntry handles long device names', () async {
      final longName = 'A' * 200;
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'test.txt',
        fileSize: 1024,
        userOrDeviceName: longName,
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      final history = await service.getHistory();
      expect(history.first.userOrDeviceName, longName);
    });
  });

  group('HistoryService - Task 7.2 - History Management', () {
    test('clearHistory removes all entries', () async {
      // Add multiple entries
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'test1.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '2',
        fileName: 'test2.txt',
        fileSize: 2048,
        userOrDeviceName: 'Device B',
        isSender: false,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      // Verify entries exist
      var history = await service.getHistory();
      expect(history.length, 2);

      // Clear history
      await service.clearHistory();
      
      // Verify all entries removed
      history = await service.getHistory();
      expect(history, isEmpty);
    });

    test('clearHistory on empty database does not throw error', () async {
      // Verify no entries exist
      var history = await service.getHistory();
      expect(history, isEmpty);

      // Clear history should not throw
      await service.clearHistory();
      
      // Verify still empty
      history = await service.getHistory();
      expect(history, isEmpty);
    });

    test('failed transfer status is recorded correctly', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'failed_transfer.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'failed',
      ));

      final history = await service.getHistory();
      expect(history.length, 1);
      expect(history.first.status, 'failed');
      expect(history.first.fileName, 'failed_transfer.txt');
    });

    test('cancelled transfer status is recorded correctly', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'cancelled_transfer.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'cancelled',
      ));

      final history = await service.getHistory();
      expect(history.length, 1);
      expect(history.first.status, 'cancelled');
    });

    test('multiple status types can coexist in history', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'completed.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '2',
        fileName: 'failed.txt',
        fileSize: 2048,
        userOrDeviceName: 'Device B',
        isSender: false,
        timestamp: DateTime.now(),
        status: 'failed',
      ));

      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '3',
        fileName: 'cancelled.txt',
        fileSize: 4096,
        userOrDeviceName: 'Device C',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'cancelled',
      ));

      final history = await service.getHistory();
      expect(history.length, 3);
      
      final statuses = history.map((e) => e.status).toSet();
      expect(statuses, containsAll(['completed', 'failed', 'cancelled']));
    });

    test('sender and receiver transfers are tracked separately', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'sent.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '2',
        fileName: 'received.txt',
        fileSize: 2048,
        userOrDeviceName: 'Device B',
        isSender: false,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      final history = await service.getHistory();
      expect(history.length, 2);
      
      final sent = history.firstWhere((e) => e.isSender);
      final received = history.firstWhere((e) => !e.isSender);
      
      expect(sent.fileName, 'sent.txt');
      expect(received.fileName, 'received.txt');
    });
  });
}
