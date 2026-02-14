import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Property 22: Universal Database Initialization', () {
    // Feature: cross-platform-compatibility, Property 22: Universal Database Initialization
    // **Validates: Requirements 10.1**
    
    test('AppDatabase should initialize successfully on all platforms', () async {
      // This property test verifies that the drift database initializes
      // successfully on all target platforms (Android, iOS, Windows)
      
      // Use in-memory database for testing
      final db = AppDatabase(NativeDatabase.memory());
      
      // Verify database can be initialized
      final isInitialized = await db.verifyInitialization();
      
      expect(isInitialized, isTrue,
          reason: 'Database should initialize successfully on ${PlatformDetector.platformName}');
      
      await db.close();
    });

    test('AppDatabase should have correct schema version after initialization', () async {
      // Verify that the database schema version is set correctly
      final db = AppDatabase(NativeDatabase.memory());
      
      // Initialize by running a query
      await db.verifyInitialization();
      
      // Check schema version
      final version = await db.getCurrentSchemaVersion();
      
      expect(version, equals(db.schemaVersion),
          reason: 'Database schema version should match expected version on ${PlatformDetector.platformName}');
      
      await db.close();
    });

    test('AppDatabase should create all tables on initialization', () async {
      // Verify that all tables are created during initialization
      final db = AppDatabase(NativeDatabase.memory());
      
      // Trigger initialization
      await db.verifyInitialization();
      
      // Verify tables exist by querying them
      await expectLater(
        db.select(db.transferHistoryTable).get(),
        completes,
        reason: 'TransferHistoryTable should be accessible',
      );
      
      await expectLater(
        db.select(db.friendsTable).get(),
        completes,
        reason: 'FriendsTable should be accessible',
      );
      
      await expectLater(
        db.select(db.friendRequestsTable).get(),
        completes,
        reason: 'FriendRequestsTable should be accessible',
      );
      
      await db.close();
    });

    test('AppDatabase should initialize consistently across multiple instances', () async {
      // Verify that multiple database instances can be initialized
      final databases = List.generate(5, (_) => AppDatabase(NativeDatabase.memory()));
      
      for (int i = 0; i < databases.length; i++) {
        final isInitialized = await databases[i].verifyInitialization();
        expect(isInitialized, isTrue,
            reason: 'Database instance $i should initialize successfully');
      }
      
      // Clean up
      for (final db in databases) {
        await db.close();
      }
    });

    test('AppDatabase should handle concurrent initialization', () async {
      // Verify that database initialization is thread-safe
      final databases = List.generate(10, (_) => AppDatabase(NativeDatabase.memory()));
      
      // Initialize all databases concurrently
      final futures = databases.map((db) => db.verifyInitialization()).toList();
      final results = await Future.wait(futures);
      
      // All should succeed
      for (int i = 0; i < results.length; i++) {
        expect(results[i], isTrue,
            reason: 'Concurrent initialization $i should succeed');
      }
      
      // Clean up
      for (final db in databases) {
        await db.close();
      }
    });

    test('AppDatabase should be instantiable on all platforms', () {
      // Verify that database can be created on any platform
      expect(
        () => AppDatabase(NativeDatabase.memory()),
        returnsNormally,
        reason: 'AppDatabase should be instantiable on ${PlatformDetector.platformName}',
      );
    });

    test('AppDatabase initialization should be idempotent', () async {
      // Verify that multiple initialization calls don't cause issues
      final db = AppDatabase(NativeDatabase.memory());
      
      // Initialize multiple times
      for (int i = 0; i < 10; i++) {
        final isInitialized = await db.verifyInitialization();
        expect(isInitialized, isTrue,
            reason: 'Initialization $i should succeed');
      }
      
      await db.close();
    });

    test('AppDatabase should support basic CRUD operations after initialization', () async {
      // Verify that database is fully functional after initialization
      final db = AppDatabase(NativeDatabase.memory());
      
      await db.verifyInitialization();
      
      // Test insert
      await db.into(db.transferHistoryTable).insert(
        TransferHistoryTableCompanion.insert(
          id: 'test-id',
          fileName: 'test.txt',
          fileSize: 1024,
          userOrDeviceName: 'Test Device',
          isSender: true,
          timestamp: DateTime.now(),
          status: 'completed',
        ),
      );
      
      // Test select
      final entries = await db.select(db.transferHistoryTable).get();
      expect(entries.length, equals(1),
          reason: 'Should be able to insert and query data');
      
      // Test update
      await db.update(db.transferHistoryTable).write(
        TransferHistoryTableCompanion(
          status: const Value('failed'),
        ),
      );
      
      // Test delete
      await db.delete(db.transferHistoryTable).go();
      
      final afterDelete = await db.select(db.transferHistoryTable).get();
      expect(afterDelete.length, equals(0),
          reason: 'Should be able to delete data');
      
      await db.close();
    });

    test('AppDatabase should initialize with correct schema on all platforms', () async {
      // Verify that schema is consistent across platforms
      final db = AppDatabase(NativeDatabase.memory());
      
      await db.verifyInitialization();
      
      // Verify schema version
      expect(db.schemaVersion, equals(2),
          reason: 'Schema version should be 2 on ${PlatformDetector.platformName}');
      
      // Verify all tables are accessible
      await expectLater(
        db.select(db.transferHistoryTable).get(),
        completes,
        reason: 'TransferHistoryTable should be accessible',
      );
      
      await expectLater(
        db.select(db.friendsTable).get(),
        completes,
        reason: 'FriendsTable should be accessible',
      );
      
      await expectLater(
        db.select(db.friendRequestsTable).get(),
        completes,
        reason: 'FriendRequestsTable should be accessible',
      );
      
      await db.close();
    });
  });
}
