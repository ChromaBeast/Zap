import 'dart:ffi';
import 'dart:io';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/services/system/history/history_service.dart';
import 'package:zap/shared/services/system/storage/sensitive_data_cipher_service.dart';
import 'package:zap/shared/services/system/storage/secure_storage_service.dart';

class _InMemoryFlutterSecureStorage extends FlutterSecureStorage {
  final Map<String, String> _values = <String, String>{};

  @override
  Future<String?> read(
          {required String key,
          AppleOptions? iOptions,
          AndroidOptions? aOptions,
          LinuxOptions? lOptions,
          WebOptions? webOptions,
          AppleOptions? mOptions,
          WindowsOptions? wOptions}) async =>
      _values[key];

  @override
  Future<void> write(
      {required String key,
      required String? value,
      AppleOptions? iOptions,
      AndroidOptions? aOptions,
      LinuxOptions? lOptions,
      WebOptions? webOptions,
      AppleOptions? mOptions,
      WindowsOptions? wOptions}) async {
    if (value == null) {
      _values.remove(key);
      return;
    }
    _values[key] = value;
  }

  @override
  Future<void> delete(
      {required String key,
      AppleOptions? iOptions,
      AndroidOptions? aOptions,
      LinuxOptions? lOptions,
      WebOptions? webOptions,
      AppleOptions? mOptions,
      WindowsOptions? wOptions}) async {
    _values.remove(key);
  }
}

void main() {
  setUpAll(() {
    if (Platform.isWindows) {
      final dartToolDir = Directory('.dart_tool');
      if (dartToolDir.existsSync()) {
        try {
          final dllFiles = dartToolDir
              .listSync(recursive: true)
              .whereType<File>()
              .where((file) => file.path.endsWith('sqlite3.dll'));
          if (dllFiles.isNotEmpty) {
            DynamicLibrary.open(dllFiles.first.path);
          }
        } catch (_) {}
      }
    }
  });

  late AppDatabase database;
  late HistoryService service;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    service = HistoryService(
      db: database,
      cipher: SensitiveDataCipherService(
        secureStorage: SecureStorageService(
          storage: _InMemoryFlutterSecureStorage(),
        ),
      ),
    );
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

    final rawEntries = await (database.select(database.transferHistoryTable)
          ..where((tbl) => tbl.id.equals(id)))
        .get();
    final entries = await service.getHistory(limit: 10);

    expect(rawEntries, hasLength(1));
    expect(rawEntries.single.filePath, isNot('C:/tmp/final.txt'));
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
      emitsThrough(predicate<List<TransferHistoryTableData>>((entries) {
        return entries.length == 1 &&
            entries.single.id == id &&
            entries.single.status == 'completed' &&
            entries.single.fileName == 'watch.txt' &&
            entries.single.filePath == 'C:/tmp/watch.txt';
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

  test('addEntry stores canonical status tokens', () async {
    await service.addEntry(TransferHistoryTableCompanion.insert(
      id: 'legacy-1',
      fileName: 'a.txt',
      fileSize: 1,
      userOrDeviceName: 'Peer',
      isSender: false,
      timestamp: DateTime(2026, 4, 5, 13),
      status: 'Rejected',
    ));

    final raw = await database.select(database.transferHistoryTable).get();
    expect(raw.single.status, 'rejected');
  });

  test('watchTerminalHistory includes skipped and excludes pending', () async {
    Future<void> add(String id, String status, int minute) {
      return service.addEntry(TransferHistoryTableCompanion.insert(
        id: id,
        fileName: '$id.txt',
        fileSize: 1,
        userOrDeviceName: 'Peer',
        isSender: true,
        timestamp: DateTime(2026, 4, 5, 14, minute),
        status: status,
      ));
    }

    await add('done', 'completed', 1);
    await add('skip', 'skipped', 2);
    await add('late', 'timeout', 3);
    await add('wip', 'pending', 4);

    final entries = await service.watchTerminalHistory(limit: 10).first;
    expect(entries.map((e) => e.id), ['late', 'skip', 'done']);
    expect(entries.first.status, 'timedout');
  });

  test('getEntry returns the decrypted row by id, null when missing', () async {
    await service.addEntry(TransferHistoryTableCompanion.insert(
      id: 'old-1',
      fileName: 'old.txt',
      fileSize: 1,
      userOrDeviceName: 'Peer',
      isSender: true,
      timestamp: DateTime(2020),
      status: 'completed',
      filePath: const Value('C:/tmp/old.txt'),
    ));

    final found = await service.getEntry('old-1');
    expect(found?.id, 'old-1');
    expect(found?.filePath, 'C:/tmp/old.txt');
    expect(await service.getEntry('missing'), isNull);
  });
}
