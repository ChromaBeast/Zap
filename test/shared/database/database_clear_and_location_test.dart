import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:zap/shared/database/connection/native.dart';
import 'package:zap/shared/database/database.dart';

void main() {
  test('clearAll empties every table, including the legacy cache', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.into(db.transferHistoryTable).insert(
          TransferHistoryTableCompanion.insert(
            id: 'a',
            fileName: 'a.txt',
            fileSize: 1,
            userOrDeviceName: 'Peer',
            isSender: true,
            timestamp: DateTime(2026, 12, 1),
            status: 'completed',
          ),
        );
    await db.customStatement(
      'CREATE TABLE lan_discovery_cache_table (cache_key TEXT PRIMARY KEY)',
    );
    await db.customStatement(
      "INSERT INTO lan_discovery_cache_table VALUES ('k')",
    );

    await db.clearAll();

    expect(await db.select(db.transferHistoryTable).get(), isEmpty);
    final cache =
        await db.customSelect('SELECT * FROM lan_discovery_cache_table').get();
    expect(cache, isEmpty);
  });

  test('clearAll works on a fresh database without the legacy cache', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await db.clearAll();
    expect(await db.select(db.friendsTable).get(), isEmpty);
  });

  group('databaseFile', () {
    late Directory root;
    late Directory documents;
    late Directory support;

    setUp(() {
      root = Directory.systemTemp.createTempSync('zap_db_');
      documents = Directory(p.join(root.path, 'Documents'))..createSync();
      support = Directory(p.join(root.path, 'Support'));
    });
    tearDown(() => root.deleteSync(recursive: true));

    Future<File> resolve({required bool desktop}) => databaseFile(
          isDesktop: desktop,
          documentsDirectory: () async => documents,
          supportDirectory: () async => support,
        );

    test('keeps phones on the app documents folder', () async {
      final file = await resolve(desktop: false);
      expect(file.path, p.join(documents.path, 'db.sqlite'));
    });

    test('moves an existing desktop database out of Documents once', () async {
      File(p.join(documents.path, 'db.sqlite')).writeAsStringSync('data');
      File(p.join(documents.path, 'db.sqlite-wal')).writeAsStringSync('wal');

      final file = await resolve(desktop: true);

      expect(file.path, p.join(support.path, 'db.sqlite'));
      expect(file.readAsStringSync(), 'data');
      expect(File('${file.path}-wal').readAsStringSync(), 'wal');
      expect(File(p.join(documents.path, 'db.sqlite')).existsSync(), isFalse);

      // A second launch leaves the moved file alone.
      File(p.join(documents.path, 'db.sqlite')).writeAsStringSync('stale');
      final again = await resolve(desktop: true);
      expect(again.readAsStringSync(), 'data');
    });
  });
}
