import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/services/history_service.dart';
import 'dart:math';

void main() {
  group('Property 6: History Database Operation Integrity', () {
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

    // Feature: unishare-testing, Property 6: History Database Operation Integrity
    // **Validates: Requirements 5.6**
    test('insert then query by ID returns same entry', () async {
      final random = Random(42); // Seed for reproducibility
      
      // Run 100 iterations with different data
      for (int i = 0; i < 100; i++) {
        final id = 'test-id-$i';
        final fileName = 'file-$i.txt';
        final fileSize = random.nextInt(1000000) + 1;
        final deviceName = 'Device-$i';
        final isSender = random.nextBool();
        final timestamp = DateTime.now().subtract(Duration(hours: i));
        final status = ['completed', 'failed', 'cancelled'][random.nextInt(3)];

        // Insert entry
        await service.addEntry(TransferHistoryTableCompanion.insert(
          id: id,
          fileName: fileName,
          fileSize: fileSize,
          userOrDeviceName: deviceName,
          isSender: isSender,
          timestamp: timestamp,
          status: status,
        ));

        // Query all entries and find by ID
        final history = await service.getHistory(limit: 150);
        final entry = history.firstWhere((e) => e.id == id);

        // Verify all fields match
        expect(entry.id, id, reason: 'ID should match on iteration $i');
        expect(entry.fileName, fileName, reason: 'fileName should match on iteration $i');
        expect(entry.fileSize, fileSize, reason: 'fileSize should match on iteration $i');
        expect(entry.userOrDeviceName, deviceName, reason: 'deviceName should match on iteration $i');
        expect(entry.isSender, isSender, reason: 'isSender should match on iteration $i');
        expect(entry.status, status, reason: 'status should match on iteration $i');
      }
    });

    test('insert multiple entries then query all returns all entries', () async {
      final random = Random(123);
      final entryCount = 50;
      final insertedIds = <String>[];

      // Insert multiple entries
      for (int i = 0; i < entryCount; i++) {
        final id = 'multi-test-$i';
        insertedIds.add(id);

        await service.addEntry(TransferHistoryTableCompanion.insert(
          id: id,
          fileName: 'file-$i.txt',
          fileSize: random.nextInt(1000000) + 1,
          userOrDeviceName: 'Device-$i',
          isSender: random.nextBool(),
          timestamp: DateTime.now().subtract(Duration(minutes: i)),
          status: 'completed',
        ));
      }

      // Query all entries
      final history = await service.getHistory();
      final retrievedIds = history.map((e) => e.id).toSet();

      // Verify all inserted IDs are present
      expect(history.length, entryCount, reason: 'Should retrieve all inserted entries');
      for (final id in insertedIds) {
        expect(retrievedIds.contains(id), true, reason: 'Should contain ID: $id');
      }
    });

    test('delete entry then query returns null', () async {
      final random = Random(456);

      for (int i = 0; i < 20; i++) {
        final id = 'delete-test-$i';

        // Insert entry
        await service.addEntry(TransferHistoryTableCompanion.insert(
          id: id,
          fileName: 'file-$i.txt',
          fileSize: random.nextInt(1000000) + 1,
          userOrDeviceName: 'Device-$i',
          isSender: random.nextBool(),
          timestamp: DateTime.now(),
          status: 'completed',
        ));

        // Verify entry exists
        var history = await service.getHistory();
        expect(history.any((e) => e.id == id), true, reason: 'Entry should exist before deletion');

        // Delete entry (using clearHistory as proxy since no delete by ID method exists)
        // In a real implementation, we would delete by ID
        await service.clearHistory();

        // Verify entry no longer exists
        history = await service.getHistory();
        expect(history.any((e) => e.id == id), false, reason: 'Entry should not exist after deletion');
      }
    });

    test('count of entries equals insertions minus deletions', () async {
      final random = Random(789);
      int expectedCount = 0;

      // Perform multiple insert and clear operations
      for (int cycle = 0; cycle < 10; cycle++) {
        final insertCount = random.nextInt(10) + 1;

        // Insert entries
        for (int i = 0; i < insertCount; i++) {
          await service.addEntry(TransferHistoryTableCompanion.insert(
            id: 'cycle-$cycle-entry-$i',
            fileName: 'file-$i.txt',
            fileSize: random.nextInt(1000000) + 1,
            userOrDeviceName: 'Device-$i',
            isSender: random.nextBool(),
            timestamp: DateTime.now(),
            status: 'completed',
          ));
          expectedCount++;
        }

        // Verify count
        var history = await service.getHistory(limit: 150);
        expect(history.length, expectedCount, 
          reason: 'Count should match after insertions in cycle $cycle');

        // Randomly clear history
        if (random.nextBool()) {
          await service.clearHistory();
          expectedCount = 0;
          
          history = await service.getHistory(limit: 150);
          expect(history.length, expectedCount, 
            reason: 'Count should be 0 after clear in cycle $cycle');
        }
      }
    });

    test('concurrent operations maintain data integrity', () async {
      // Test that multiple rapid insertions maintain integrity
      final futures = <Future>[];
      
      for (int i = 0; i < 50; i++) {
        futures.add(service.addEntry(TransferHistoryTableCompanion.insert(
          id: 'concurrent-$i',
          fileName: 'file-$i.txt',
          fileSize: 1024 * i,
          userOrDeviceName: 'Device-$i',
          isSender: i % 2 == 0,
          timestamp: DateTime.now(),
          status: 'completed',
        )));
      }

      // Wait for all insertions to complete
      await Future.wait(futures);

      // Verify all entries were inserted
      final history = await service.getHistory();
      expect(history.length, 50, reason: 'All concurrent insertions should succeed');

      // Verify no data corruption
      for (int i = 0; i < 50; i++) {
        final entry = history.firstWhere((e) => e.id == 'concurrent-$i');
        expect(entry.fileName, 'file-$i.txt');
        expect(entry.fileSize, 1024 * i);
        expect(entry.isSender, i % 2 == 0);
      }
    });
  });
}
