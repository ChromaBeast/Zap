import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/recovery/transfer_recovery_service.dart';
import '../../../../../../shared/get_storage_test_support.dart';
import '../../../../../../shared/fake_encrypted_local_storage.dart';

class _BrokenStorage extends FakeEncryptedLocalStorage {
  @override
  Future<dynamic> readJson(String key) async {
    throw StateError('locked');
  }
}

const key = 'transfer.recovery.jobs';
TransferRecoveryJob job(String id,
        {String path = '__content_uri__', DateTime? at}) =>
    TransferRecoveryJob(
        jobId: id,
        kind: TransferRecoveryKind.remoteDirect,
        files: [
          TransferRecoveryFile(
              transferId: '$id-file',
              fileName: 'a',
              fileSize: 10,
              filePath: path)
        ],
        updatedAt: at ?? DateTime.now());
Future<void> settleWrites() => Future<void>.delayed(Duration.zero);
void main() {
  late GetStorage storage;
  late FakeEncryptedLocalStorage secure;
  setUp(() async {
    storage = await initTestStorage('recovery');
    secure = FakeEncryptedLocalStorage();
  });
  test(
      'upsert, update and removal preserve other jobs and serialize latest state',
      () async {
    final service =
        TransferRecoveryService(storage: storage, encryptedStorage: secure);
    service.upsertJob(job('a'));
    service.upsertJob(job('b'));
    service.upsertJob(job('a').copyWith(status: 'Retry'));
    expect(service.jobs, hasLength(2));
    expect(service.jobForTransferId('a-file')!.status, 'Retry');
    expect(service.jobForTransferId('missing'), isNull);
    expect(
        service.jobsForKind(TransferRecoveryKind.remoteDirect), hasLength(2));
    expect(service.jobsForKind(TransferRecoveryKind.friendShare), isEmpty);
    service.updateJob('missing', status: 'ignored');
    service.updateJob('a',
        status: 'Queued', detail: 'waiting', metadata: {'attempt': 2});
    expect(service.jobs.first.detail, 'waiting');
    service.removeTransferIds([]);
    service.removeTransferIds(['a-file']);
    expect(service.jobs.single.jobId, 'b');
    service.removeJob('b');
    await settleWrites();
    expect(secure.store[key], isEmpty);
  });
  test(
      'encrypted hydration overrides legacy data and prunes expired or absent files',
      () async {
    final temp = await Directory.systemTemp.createTemp('zap_recovery');
    addTearDown(() => temp.delete(recursive: true));
    final file = await File('${temp.path}/a').writeAsString('content');
    await storage.write(key, [job('legacy').toJson()]);
    secure.store[key] = [
      job('live', path: file.path).toJson(),
      job('content').toJson(),
      job('absent', path: '${temp.path}/absent').toJson(),
      job('expired', at: DateTime.now().subtract(const Duration(days: 8)))
          .toJson(),
      {'jobId': '', 'files': []},
      'invalid'
    ];
    final service =
        TransferRecoveryService(storage: storage, encryptedStorage: secure)
          ..onInit();
    await settleWrites();
    expect(service.jobs.map((j) => j.jobId), ['live', 'content']);
    expect(storage.hasData(key), isFalse);
    expect((secure.store[key] as List).length, 2);
  });
  test(
      'legacy jobs migrate into encrypted storage and malformed root is ignored',
      () async {
    await storage.write(key, [job('legacy').toJson()]);
    final service =
        TransferRecoveryService(storage: storage, encryptedStorage: secure)
          ..onInit();
    await settleWrites();
    expect(service.jobs.single.jobId, 'legacy');
    expect(storage.hasData(key), isFalse);
    expect(secure.store[key], hasLength(1));
    await storage.write(key, 'invalid');
    final empty = TransferRecoveryService(
        storage: storage, encryptedStorage: FakeEncryptedLocalStorage())
      ..onInit();
    await settleWrites();
    expect(empty.jobs, isEmpty);
  });
  test('secure read failure recovers available legacy jobs', () async {
    await storage.write(key, [job('legacy').toJson()]);
    final service = TransferRecoveryService(
        storage: storage, encryptedStorage: _BrokenStorage())
      ..onInit();
    await settleWrites();
    expect(service.jobs.single.jobId, 'legacy');
  });
}
