import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_transfer_models.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/models/share_content_kind.dart';
import 'package:zap/shared/state/zap.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import '../../../../../../shared/fake_encrypted_local_storage.dart';

void main() {
  late GetStorage storage;

  setUp(() async {
    Zap.reset();
    Zap.testMode = true;
    storage = await initTestStorage('transfer_history_metadata_service_test');
  });

  tearDown(() {
    Zap.reset();
  });

  test('stores fallback metadata under the history id', () {
    final service = _service(storage);
    expect(service.metadataForHistory('h1'), isNull);

    service.attachToHistory(
      'h1',
      fallback: _meta('h1').copyWith(routeType: TransferRouteType.direct),
    );

    final stored = service.metadataForHistory('h1');
    expect(stored!.historyId, 'h1');
    expect(stored.routeType, TransferRouteType.direct);
  });

  test('stages by transferId and ignores entries without any key', () {
    final service = _service(storage);
    service.stageTransfer(_meta('hist-1').copyWith(transferId: 'tx-1'));
    service.stageTransfer(const TransferHistoryMetadata(historyId: ''));

    service.attachToHistory(
      'hist-1',
      transferId: 'tx-1',
      fallback: _meta('hist-1').copyWith(status: 'from-fallback'),
    );

    final attached = service.metadataForHistory('hist-1')!;
    expect(attached.transferId, 'tx-1');
    expect(attached.status, 'from-fallback');
  });

  test('updateStagedTransfer ignores unknown ids and patches reach attach', () {
    final service = _service(storage);
    service.stageTransfer(_meta('hist-1').copyWith(transferId: 'tx-1'));
    service.updateStagedTransfer('unknown-id', status: 'nope');
    service.updateStagedTransfer(
      'tx-1',
      routeType: TransferRouteType.relay,
      encrypted: true,
      verificationState: TransferVerificationState.verified,
      senderLabel: 'Phone',
      savedPath: '/out/a.txt',
      completedAt: DateTime.fromMillisecondsSinceEpoch(5000),
      status: 'completed',
      detail: 'Relay connection ok',
    );
    service.attachToHistory(
      'hist-1',
      transferId: 'tx-1',
      fallback: _meta('hist-fallback'),
    );

    final patched = service.metadataForHistory('hist-1')!;
    expect(patched.routeType, TransferRouteType.relay);
    expect(patched.encrypted, isTrue);
    expect(patched.verificationState, TransferVerificationState.verified);
    expect(patched.senderLabel, 'Phone');
    expect(patched.savedPath, '/out/a.txt');
    expect(patched.completedAt, DateTime.fromMillisecondsSinceEpoch(5000));
    expect(patched.status, 'completed');
    expect(patched.detail, 'Relay connection ok');
  });

  test('attach fills unknown staged fields from fallback and ORs encryption',
      () {
    final service = _service(storage);
    service.stageTransfer(_meta('hist-1').copyWith(transferId: 'tx-1'));
    service.attachToHistory(
      'hist-1',
      transferId: 'tx-1',
      fallback: _meta('fallback').copyWith(
        routeType: TransferRouteType.direct,
        encrypted: true,
        verificationState: TransferVerificationState.failed,
        senderLabel: 'Sender',
        savedPath: '/fallback/out.bin',
        targetKind: TransferTargetKind.friend,
        targetUid: 'uid-9',
        startedAt: DateTime.fromMillisecondsSinceEpoch(100),
        completedAt: DateTime.fromMillisecondsSinceEpoch(200),
        status: 'completed',
      ),
    );

    final merged = service.metadataForHistory('hist-1')!;
    expect(merged.transferId, 'tx-1');
    expect(merged.routeType, TransferRouteType.direct);
    expect(merged.encrypted, isTrue);
    expect(merged.verificationState, TransferVerificationState.failed);
    expect(merged.targetKind, TransferTargetKind.friend);
    expect(merged.senderLabel, 'Sender');
    expect(merged.savedPath, '/fallback/out.bin');
    expect(merged.targetUid, 'uid-9');
    expect(merged.startedAt, DateTime.fromMillisecondsSinceEpoch(100));
    expect(merged.completedAt, DateTime.fromMillisecondsSinceEpoch(200));
    expect(merged.status, 'completed');

    service.updateStagedTransfer('tx-1', status: 'zombie');
    expect(service.metadataForHistory('hist-1')!.status, 'completed');
  });

  test('known staged values win over fallback values', () {
    final service = _service(storage);
    service.stageTransfer(_meta('hist-2').copyWith(
      transferId: 'tx-2',
      routeType: TransferRouteType.nearby,
      verificationState: TransferVerificationState.skipped,
      senderLabel: 'Staged sender',
    ));

    service.attachToHistory(
      'hist-2',
      transferId: 'tx-2',
      fallback: _meta('fallback').copyWith(
        routeType: TransferRouteType.relay,
        encrypted: true,
        verificationState: TransferVerificationState.verified,
        senderLabel: 'Fallback sender',
        savedPath: '/fallback/out.bin',
      ),
    );

    final merged = service.metadataForHistory('hist-2')!;
    expect(merged.routeType, TransferRouteType.nearby);
    expect(merged.verificationState, TransferVerificationState.skipped);
    expect(merged.senderLabel, 'Staged sender');
    expect(merged.savedPath, '/fallback/out.bin');
    expect(merged.encrypted, isTrue);
  });

  test('explicit attach arguments win over the merged base', () {
    final service = _service(storage);
    service.stageTransfer(_meta('hist-3').copyWith(transferId: 'tx-3'));
    service.attachToHistory(
      'hist-3',
      transferId: 'tx-3',
      fallback: _meta('fallback'),
      savedPath: '/final/out.bin',
      completedAt: DateTime.fromMillisecondsSinceEpoch(900),
      status: 'cancelled',
    );

    final attached = service.metadataForHistory('hist-3')!;
    expect(attached.savedPath, '/final/out.bin');
    expect(attached.completedAt, DateTime.fromMillisecondsSinceEpoch(900));
    expect(attached.status, 'cancelled');

    service.attachToHistory(
      'hist-4',
      fallback: _meta('fallback'),
      workflowStatus: TransferWorkflowStatus.completed,
    );
    expect(service.metadataForHistory('hist-4')!.status,
        TransferWorkflowStatus.completed.wireName);
  });

  test('batch queries filter, sort, and reject blank ids', () {
    final service = _service(storage);
    expect(service.metadataForBatch(null), isEmpty);
    expect(service.metadataForBatch(''), isEmpty);

    final later = DateTime.fromMillisecondsSinceEpoch(2000);
    final earlier = DateTime.fromMillisecondsSinceEpoch(1000);
    service.attachToHistory(
      'b-late',
      fallback: _meta('b-late')
          .copyWith(batchId: 'batch-1', startedAt: earlier, completedAt: later),
    );
    service.attachToHistory(
      'b-early',
      fallback:
          _meta('b-early').copyWith(batchId: 'batch-1', startedAt: earlier),
    );
    service.attachToHistory(
      'other',
      fallback: _meta('other').copyWith(batchId: 'batch-2'),
    );

    final ordered = service.metadataForBatch('batch-1');
    expect(ordered.map((m) => m.historyId), ['b-early', 'b-late']);
    expect(ordered.first.startedAt, earlier);
    expect(ordered.last.completedAt, later);
  });

  test('removeHistory deletes only the requested entry', () {
    final service = _service(storage);
    service.attachToHistory('h1', fallback: _meta('h1'));
    service.attachToHistory('h2', fallback: _meta('h2'));

    service.removeHistory('h1');

    expect(service.metadataForHistory('h1'), isNull);
    expect(service.metadataForHistory('h2'), isNotNull);
  });

  test('clearAll wipes entries, staged data, and both persisted keys', () {
    final encrypted = FakeEncryptedLocalStorage();
    final service = _service(storage, encrypted);
    service.stageTransfer(_meta('s1').copyWith(transferId: 'tx-s'));
    service.attachToHistory('h1', fallback: _meta('h1'));

    service.clearAll();

    expect(service.metadataForHistory('h1'), isNull);
    expect(encrypted.store['history.metadata.entries'], isNull);
    expect(encrypted.store['history.metadata.staged'], isNull);
  });

  test('hydrates legacy plaintext entries from GetStorage', () async {
    storage.write('history.metadata.entries', {
      'legacy-1': _meta('legacy-1').toJson(),
    });
    final encrypted = FakeEncryptedLocalStorage();
    final service = _service(storage, encrypted);

    service.onInit();
    await settle();

    expect(service.metadataForHistory('legacy-1'), isNotNull);
    expect(storage.read('history.metadata.entries'), isNull);
    expect(encrypted.store['history.metadata.entries'], isNotNull);
  });

  test('rehydrates prior sessions from the encrypted store', () async {
    final encrypted = FakeEncryptedLocalStorage();
    final first = _service(storage, encrypted);
    first.onInit();
    await settle();
    first.attachToHistory(
      'hist-r',
      transferId: 'tx-r',
      fallback: _meta('hist-r').copyWith(transferId: 'tx-r'),
      completedAt: DateTime.fromMillisecondsSinceEpoch(7777),
      status: 'completed',
    );

    await first.flush();
    final second = _service(storage, encrypted);
    second.onInit();
    await settle();

    final restored = second.metadataForHistory('hist-r')!;
    expect(restored.completedAt, DateTime.fromMillisecondsSinceEpoch(7777));
    expect(restored.status, 'completed');
  });

  test('a reused id does not overwrite a finished transfer', () async {
    final service = _service(storage);
    expect(await service.historyIdForReceived('tx-1'), 'tx-1');
    // Another file with that id that arrives before the first is recorded.
    expect(await service.historyIdForReceived('tx-1'), isNot('tx-1'));
    service.attachToHistory('tx-1',
        received: true, fallback: _meta('tx-1'), status: 'failed');
    expect(await service.historyIdForReceived('tx-1'), 'tx-1');
    for (final status in ['completed', 'skipped', 'done']) {
      service.attachToHistory('tx-1',
          received: true, fallback: _meta('tx-1'), status: status);
      expect(await service.historyIdForReceived('tx-1'), isNot('tx-1'),
          reason: status);
    }
  });

  test('a received file leaves a send with the same id alone', () async {
    final service = _service(storage);
    service.stageTransfer(_meta('tx-1').copyWith(
      transferId: 'tx-1',
      sourcePath: '/mine/a.txt',
      targetKind: TransferTargetKind.nearby,
    ));
    service.stageReceivedContentKind('tx-1', ShareContentKind.link);
    final receivedId = await service.historyIdForReceived('tx-1');
    expect(receivedId, isNot('tx-1'));
    service.attachToHistory(receivedId,
        transferId: 'tx-1', received: true, fallback: _meta(receivedId));
    expect(service.metadataForHistory(receivedId)!.sourcePath, isNull);

    service.attachToHistory('tx-1', transferId: 'tx-1', status: 'completed');
    final sent = service.metadataForHistory('tx-1')!;
    expect(sent.sourcePath, '/mine/a.txt');
    expect(sent.contentKind, ShareContentKind.file);
  });

  test('a received file cannot take the id of a send that staged nothing',
      () async {
    final service = _service(storage);
    service.markOwnSend('tx-1');
    service.stageContentKind('tx-1', ShareContentKind.link);
    final receivedId = await service.historyIdForReceived('tx-1');
    expect(receivedId, isNot('tx-1'));
    service.attachToHistory(receivedId,
        transferId: 'tx-1', received: true, fallback: _meta(receivedId));
    expect(service.metadataForHistory(receivedId)!.contentKind,
        ShareContentKind.file);
  });

  test('changes made while the saved entries load are merged with them',
      () async {
    final encrypted = FakeEncryptedLocalStorage();
    encrypted.store['history.metadata.entries'] = {
      for (final id in ['old', 'gone'])
        id: _meta(id).copyWith(status: 'completed').toJson(),
    };
    final service = _service(storage, encrypted);
    service.onInit();
    service.attachToHistory('new', fallback: _meta('new'));
    service.removeHistory('gone');
    // The id is taken, which only the entries still loading know.
    expect(await service.historyIdForReceived('old'), isNot('old'));
    await service.flush();
    final saved = encrypted.store['history.metadata.entries']! as Map;
    expect(saved.keys, unorderedEquals(['old', 'new']));
  });

  test('loading does not delete entries kept in the same storage', () async {
    final shared = _SharedContainerStorage(storage);
    final first = TransferHistoryMetadataService(
        storage: storage, encryptedStorage: shared);
    first.onInit();
    await settle();
    first.attachToHistory('h1', fallback: _meta('h1'));
    await first.flush();
    for (var restart = 0; restart < 2; restart++) {
      final next = TransferHistoryMetadataService(
          storage: storage, encryptedStorage: shared);
      next.onInit();
      await settle();
      expect(next.metadataForHistory('h1'), isNotNull, reason: '$restart');
    }
  });

  test('staged transfers are bounded, and the oldest go first', () async {
    final encrypted = FakeEncryptedLocalStorage();
    final service = _service(storage, encrypted);
    const limit = TransferHistoryMetadataService.maxStagedTransfers;
    for (var i = 0; i < limit + 5; i++) {
      service.stageTransfer(_meta('h$i').copyWith(transferId: 'tx-$i'));
    }
    await service.flush();
    final saved = encrypted.store['history.metadata.staged']! as Map;
    expect(saved.keys, contains('tx-${limit + 4}'));
    expect(saved.keys, isNot(contains('tx-4')));
    // Evicted, so nothing is left to attach.
    service.attachToHistory('h0', transferId: 'tx-0');
    expect(service.metadataForHistory('h0'), isNull);
    service.attachToHistory('h9', transferId: 'tx-9');
    expect(service.metadataForHistory('h9'), isNotNull);
  });

  test('maps WebRTC connection routes to history route types', () {
    final service = _service(storage);
    expect(service.routeTypeForWebRtc(WebRTCConnectionRoute.localNetwork),
        TransferRouteType.direct);
    expect(service.routeTypeForWebRtc(WebRTCConnectionRoute.directInternet),
        TransferRouteType.direct);
    expect(service.routeTypeForWebRtc(WebRTCConnectionRoute.relayed),
        TransferRouteType.relay);
    expect(service.routeTypeForWebRtc(WebRTCConnectionRoute.unknown),
        TransferRouteType.unknown);
  });
}

TransferHistoryMetadataService _service(GetStorage storage,
        [FakeEncryptedLocalStorage? encrypted]) =>
    TransferHistoryMetadataService(
      storage: storage,
      encryptedStorage: encrypted ?? FakeEncryptedLocalStorage(),
    );

/// Keeps its payload under the same key of the same container, as the real
/// service does by default.
class _SharedContainerStorage extends FakeEncryptedLocalStorage {
  _SharedContainerStorage(this._container);

  final GetStorage _container;

  @override
  Future<void> writeJson(String key, Object value) =>
      _container.write(key, {'v': '1', 'c': jsonEncode(value)});

  @override
  Future<dynamic> readJson(String key) async {
    final raw = _container.read<Map<dynamic, dynamic>>(key);
    final payload = raw?['c'];
    return payload is String ? jsonDecode(payload) : null;
  }

  @override
  Future<void> remove(String key) => _container.remove(key);
}

TransferHistoryMetadata _meta(String historyId) =>
    TransferHistoryMetadata(historyId: historyId);

Future<void> settle() async {
  for (var i = 0; i < 25; i += 1) {
    await Future<void>.delayed(Duration.zero);
  }
  await Future<void>.delayed(const Duration(milliseconds: 5));
}
