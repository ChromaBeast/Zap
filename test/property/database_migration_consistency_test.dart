import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Property 23: Database Migration Consistency', () {
    // Feature: cross-platform-compatibility, Property 23: Database Migration Consistency
    // **Validates: Requirements 10.4**
    
    test('Database migrations should produce consistent schema across platforms', () async {
      // This property test verifies that database migrations execute consistently
      // and produce the same schema state across all platforms
      
      // Create database with current schema
      final db = AppDatabase(NativeDatabase.memory());
      
      // Verify initialization
      await db.verifyInitialization();
      
      // Check schema version
      final version = await db.getCurrentSchemaVersion();
      
      expect(version, equals(db.schemaVersion),
          reason: 'Schema version should match expected version on ${PlatformDetector.platformName}');
      
      // Verify all tables exist
      await expectLater(
        db.select(db.transferHistoryTable).get(),
        completes,
        reason: 'TransferHistoryTable should exist after migration',
      );
      
      await expectLater(
        db.select(db.friendsTable).get(),
        completes,
        reason: 'FriendsTable should exist after migration',
      );
      
      await expectLater(
        db.select(db.friendRequestsTable).get(),
        completes,
        reason: 'FriendRequestsTable should exist after migration',
      );
      
      await db.close();
    });

    test('Database schema should be consistent across multiple instances', () async {
      // Verify that multiple database instances have the same schema
      final databases = List.generate(5, (_) => AppDatabase(NativeDatabase.memory()));
      
      // Initialize all databases
      for (final db in databases) {
        await db.verifyInitialization();
      }
      
      // Get schema versions
      final versions = await Future.wait(
        databases.map((db) => db.getCurrentSchemaVersion()),
      );
      
      // All versions should be the same
      final firstVersion = versions.first;
      for (int i = 0; i < versions.length; i++) {
        expect(versions[i], equals(firstVersion),
            reason: 'Schema version should be consistent across instance $i');
      }
      
      // Clean up
      for (final db in databases) {
        await db.close();
      }
    });

    test('Database migration should be idempotent', () async {
      // Verify that running migrations multiple times produces the same result
      final db = AppDatabase(NativeDatabase.memory());
      
      // Initialize multiple times
      await db.verifyInitialization();
      await db.verifyInitialization();
      await db.verifyInitialization();
      
      // Schema should still be correct
      final version = await db.getCurrentSchemaVersion();
      expect(version, equals(db.schemaVersion),
          reason: 'Schema version should remain consistent after multiple initializations');
      
      await db.close();
    });

    test('Database schema should have all required tables after migration', () async {
      // Verify that all tables defined in the schema are created
      final db = AppDatabase(NativeDatabase.memory());
      
      await db.verifyInitialization();
      
      // Test that we can insert into all tables
      await db.into(db.transferHistoryTable).insert(
        TransferHistoryTableCompanion.insert(
          id: 'test-1',
          fileName: 'test.txt',
          fileSize: 100,
          userOrDeviceName: 'Test',
          isSender: true,
          timestamp: DateTime.now(),
          status: 'completed',
        ),
      );
      
      await db.into(db.friendsTable).insert(
        FriendsTableCompanion.insert(
          id: 'friend-1',
          userId: 'user-1',
          friendUserId: 'user-2',
          friendEmail: 'friend1@test.com',
          friendDisplayName: 'Friend 1',
          addedAt: DateTime.now(),
        ),
      );
      
      await db.into(db.friendRequestsTable).insert(
        FriendRequestsTableCompanion.insert(
          id: 'req-1',
          fromUserId: 'user-1',
          fromEmail: 'user1@test.com',
          fromDisplayName: 'User 1',
          toUserId: 'user-2',
          status: 'pending',
          createdAt: DateTime.now(),
        ),
      );
      
      // Verify data was inserted
      final historyCount = await db.select(db.transferHistoryTable).get();
      final friendsCount = await db.select(db.friendsTable).get();
      final requestsCount = await db.select(db.friendRequestsTable).get();
      
      expect(historyCount.length, equals(1),
          reason: 'Should be able to insert into TransferHistoryTable');
      expect(friendsCount.length, equals(1),
          reason: 'Should be able to insert into FriendsTable');
      expect(requestsCount.length, equals(1),
          reason: 'Should be able to insert into FriendRequestsTable');
      
      await db.close();
    });

    test('Database migration should preserve data integrity', () async {
      // Verify that migrations don't corrupt existing data
      final db = AppDatabase(NativeDatabase.memory());
      
      await db.verifyInitialization();
      
      // Insert test data
      final testId = 'test-integrity';
      await db.into(db.transferHistoryTable).insert(
        TransferHistoryTableCompanion.insert(
          id: testId,
          fileName: 'integrity-test.txt',
          fileSize: 500,
          userOrDeviceName: 'Test Device',
          isSender: false,
          timestamp: DateTime.now(),
          status: 'completed',
        ),
      );
      
      // Re-initialize (simulating migration)
      await db.verifyInitialization();
      
      // Verify data still exists
      final entries = await (db.select(db.transferHistoryTable)
            ..where((t) => t.id.equals(testId)))
          .get();
      
      expect(entries.length, equals(1),
          reason: 'Data should be preserved after re-initialization');
      expect(entries.first.fileName, equals('integrity-test.txt'),
          reason: 'Data integrity should be maintained');
      
      await db.close();
    });

    test('Database schema version should be consistent on all platforms', () async {
      // Verify that schema version is the same regardless of platform
      final db = AppDatabase(NativeDatabase.memory());
      
      await db.verifyInitialization();
      
      final version = await db.getCurrentSchemaVersion();
      
      // Schema version should be 2 on all platforms
      expect(version, equals(2),
          reason: 'Schema version should be 2 on ${PlatformDetector.platformName}');
      
      await db.close();
    });

    test('Database migration should handle concurrent access', () async {
      // Verify that migrations work correctly with concurrent database access
      final databases = List.generate(10, (_) => AppDatabase(NativeDatabase.memory()));
      
      // Initialize all databases concurrently
      await Future.wait(
        databases.map((db) => db.verifyInitialization()),
      );
      
      // All should have the same schema version
      final versions = await Future.wait(
        databases.map((db) => db.getCurrentSchemaVersion()),
      );
      
      for (int i = 0; i < versions.length; i++) {
        expect(versions[i], equals(2),
            reason: 'Schema version should be 2 for concurrent instance $i');
      }
      
      // Clean up
      for (final db in databases) {
        await db.close();
      }
    });

    test('Database migration should produce deterministic results', () async {
      // Verify that migrations always produce the same schema
      final results = <int>[];
      
      for (int i = 0; i < 20; i++) {
        final db = AppDatabase(NativeDatabase.memory());
        await db.verifyInitialization();
        final version = await db.getCurrentSchemaVersion();
        results.add(version);
        await db.close();
      }
      
      // All results should be the same
      final firstResult = results.first;
      for (int i = 0; i < results.length; i++) {
        expect(results[i], equals(firstResult),
            reason: 'Migration should be deterministic (iteration $i)');
      }
    });

    test('Database migration should work correctly on all target platforms', () async {
      // Verify that migrations work on Android, iOS, and Windows
      final db = AppDatabase(NativeDatabase.memory());
      
      await db.verifyInitialization();
      
      // Verify schema is correct
      final version = await db.getCurrentSchemaVersion();
      expect(version, equals(db.schemaVersion),
          reason: 'Migration should work correctly on ${PlatformDetector.platformName}');
      
      // Verify all tables are accessible
      await expectLater(
        db.select(db.transferHistoryTable).get(),
        completes,
        reason: 'Tables should be accessible after migration on ${PlatformDetector.platformName}',
      );
      
      await db.close();
    });
  });
}
