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

  group('HistoryService Tasks', () {
    test('addEntry and getHistory smoke test', () async {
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
    });

    test('clearHistory should remove all entries', () async {
      await service.addEntry(TransferHistoryTableCompanion.insert(
        id: '1',
        fileName: 'test.txt',
        fileSize: 1024,
        userOrDeviceName: 'Device A',
        isSender: true,
        timestamp: DateTime.now(),
        status: 'completed',
      ));

      await service.clearHistory();
      final history = await service.getHistory();
      expect(history.isEmpty, true);
    });
  });
}
