import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';

void main() {
  late AppDatabase database;
  late HistoryService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = HistoryService(db: database);
  });

  tearDown(() async {
    await database.close();
  });

  test('addEntry updates an existing history row with the same id', () async {
    const id = 'transfer-1';
    final firstTimestamp = DateTime(2026, 4, 5, 10);
    final secondTimestamp = DateTime(2026, 4, 5, 11);

    await service.addEntry(TransferHistoryTableCompanion.insert(
      id: id,
      fileName: 'draft.txt',
      fileSize: 128,
      userOrDeviceName: 'Receiver',
      isSender: true,
      timestamp: firstTimestamp,
      status: 'failed',
      filePath: const Value('C:/tmp/draft.txt'),
    ));

    await service.addEntry(TransferHistoryTableCompanion.insert(
      id: id,
      fileName: 'draft.txt',
      fileSize: 128,
      userOrDeviceName: 'Receiver',
      isSender: true,
      timestamp: secondTimestamp,
      status: 'completed',
      filePath: const Value('C:/tmp/final.txt'),
    ));

    final entries = await service.getHistory(limit: 10);

    expect(entries, hasLength(1));
    expect(entries.single.id, id);
    expect(entries.single.status, 'completed');
    expect(entries.single.timestamp, secondTimestamp);
    expect(entries.single.filePath, 'C:/tmp/final.txt');
  });

  test('watchHistory emits updates when history changes', () async {
    const id = 'transfer-watch-1';
    final stream = service.watchHistory(limit: 10);

    final expectation = expectLater(
      stream,
      emits(predicate<List<TransferHistoryTableData>>((entries) {
        return entries.length == 1 &&
            entries.single.id == id &&
            entries.single.status == 'completed';
      })),
    );

    await service.addEntry(TransferHistoryTableCompanion.insert(
      id: id,
      fileName: 'watch.txt',
      fileSize: 256,
      userOrDeviceName: 'Receiver',
      isSender: true,
      timestamp: DateTime(2026, 4, 5, 12),
      status: 'completed',
      filePath: const Value('C:/tmp/watch.txt'),
    ));

    await expectation;
  });
}
