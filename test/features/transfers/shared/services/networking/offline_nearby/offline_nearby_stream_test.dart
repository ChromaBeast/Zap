import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_stream_frames.dart';

import '../../../../../../shared/get_storage_test_support.dart';
import 'offline_nearby_stream_harness.dart';

const _mb = 1024 * 1024;
const _streamPath = '/nearby/upload-stream';
const _chunkPath = '/nearby/upload';

bool _isCancelled(Object e) =>
    e.toString().contains('OfflineNearbyTransferCancelledException');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StreamHarness h;

  setUpAll(() async {
    HttpOverrides.global = null; // the test binding stubs HTTP with 400s
    await initTestStorage('nearby_stream');
    await GetStorage.init();
  });
  setUp(() async => h = await StreamHarness.create());
  tearDown(() async => h.dispose());

  Future<void> expectReceived(File source) async {
    final files = await h.received();
    expect(files, hasLength(1));
    expect(await files.single.readAsBytes(), await source.readAsBytes());
  }

  group('v3 streamed upload', () {
    test('v3 to v3 sends the file as one request', () async {
      final source = await h.makeFile(5 * _mb + 123);
      final offer = await h.offer(source);
      await h.send(offer);
      await expectReceived(source);
      expect(h.receiver.debugRouteHits[_streamPath], 1);
      expect(h.receiver.debugRouteHits[_chunkPath], isNull);
      expect(h.sender.debugTransfer(offer.transferId)?.status, 'Completed');
      expect(h.receiver.debugTransfer(offer.transferId)?.status, 'Completed');
    });

    test('empty file streams a single empty frame', () async {
      final source = await h.makeFile(0);
      await h.send(await h.offer(source));
      await expectReceived(source);
      expect(h.receiver.debugRouteHits[_streamPath], 1);
    });

    test('v3 sender falls back to per-chunk for a v2 receiver', () async {
      h.receiver.debugEmulateLegacyReceiver(true);
      final source = await h.makeFile(2 * _mb + 5);
      await h.send(await h.offer(source));
      await expectReceived(source);
      expect(h.receiver.debugRouteHits[_chunkPath], 3);
      expect(h.receiver.debugRouteHits[_streamPath], isNull);
    });

    test('v2 sender still uploads per chunk to a v3 receiver', () async {
      final source = await h.makeFile(2 * _mb + 5);
      await h.send(await h.offer(source), forceLegacy: true);
      await expectReceived(source);
      expect(h.receiver.debugRouteHits[_chunkPath], 3);
      expect(h.receiver.debugRouteHits[_streamPath], isNull);
    });

    test('resumes from the receiver chunk index', () async {
      final source = await h.makeFile(5 * _mb + 123);
      final offer = await h.offer(source);
      final partial = h.temp(offer.transferId);
      await partial.parent.create(recursive: true);
      await partial
          .writeAsBytes((await source.readAsBytes()).sublist(0, 2 * _mb));
      await h.send(offer);
      await expectReceived(source);
      expect(h.receiver.debugRouteHits[_streamPath], 1);
      expect(h.proxy.uploadBytes, lessThan(4 * _mb));
      expect(
        h.proxy.uploadBytes,
        greaterThan(NearbyStreamFraming.bodyLength(
                fileSize: source.lengthSync(),
                chunkSize: _mb,
                startChunk: 2,
                digestTrailer: true) -
            1),
      );
    });

    test('a corrupted frame fails the file and keeps verified chunks',
        () async {
      final source = await h.makeFile(4 * _mb);
      final offer = await h.offer(source);
      h.proxy.corruptAtByte = _mb + _mb ~/ 2;
      await expectLater(
          h.send(offer),
          throwsA(
              predicate((e) => e.toString().contains('chunk-auth-failed'))));
      expect(await h.received(), isEmpty);
      expect(h.temp(offer.transferId).lengthSync(), _mb);
      expect(h.receiver.debugTransfer(offer.transferId)?.status,
          'Failed (receive)');
    });

    test('sender cancel stops the stream mid-file', () async {
      final source = await h.makeFile(16 * _mb);
      final offer = await h.offer(source);
      h.proxy
        ..delay = const Duration(milliseconds: 2)
        ..triggerAtByte = 3 * _mb
        ..onTrigger = () => h.sender.debugCancelOutgoing(offer.transferId);
      await expectLater(h.send(offer), throwsA(predicate(_isCancelled)));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await h.received(), isEmpty);
      expect(h.proxy.uploadBytes, lessThan(14 * _mb));
    });

    test('receiver cancel ends the sender with a cancelled result', () async {
      final source = await h.makeFile(16 * _mb);
      final offer = await h.offer(source);
      h.proxy
        ..delay = const Duration(milliseconds: 2)
        ..triggerAtByte = 3 * _mb
        ..onTrigger = () =>
            h.receiver.debugCancelIncoming(offer.requestId, offer.transferId);
      await expectLater(h.send(offer), throwsA(predicate(_isCancelled)));
      await Future<void>.delayed(const Duration(milliseconds: 300));
      expect(await h.received(), isEmpty);
      expect(h.temp(offer.transferId).existsSync(), isFalse);
    });

    // A finished receiver cancel drops the secure session; the resume query
    // must still answer "cancelled" once, without a second header write.
    test('resume query after the receiver dropped the session says cancelled',
        () async {
      final source = await h.makeFile(2 * _mb);
      final offer = await h.offer(source);
      await h.receiver.debugCancelIncoming(offer.requestId, offer.transferId);
      await expectLater(h.send(offer), throwsA(predicate(_isCancelled)));
      expect(h.receiver.debugRouteHits[_streamPath], isNull);
      expect(await h.received(), isEmpty);
    });
  });
}
