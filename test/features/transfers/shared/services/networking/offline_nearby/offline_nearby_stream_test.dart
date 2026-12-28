import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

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

  void expectIntegrityFailure(String transferId) {
    final transfer = h.receiver.debugTransfer(transferId);
    expect(transfer?.status, 'Failed (receive)');
    expect(transfer?.detail, contains('Integrity verification failed'));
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

    test('an up-front sha256 is checked against the streamed digest', () async {
      final source = await h.makeFile(3 * _mb + 7);
      final digest = sha256.convert(await source.readAsBytes()).toString();
      final offer =
          await h.offer(source, sha256: digest, deferredSha256: false);
      await h.send(offer, deferredSha256: false);
      await expectReceived(source);
      expect(h.receiver.debugTransfer(offer.transferId)?.status, 'Completed');
    });

    test('bytes that do not match the declared sha256 fail the file', () async {
      final source = await h.makeFile(3 * _mb + 7);
      final other = sha256.convert([1, 2, 3]).toString();
      final offer = await h.offer(source, sha256: other, deferredSha256: false);
      await expectLater(
          h.send(offer, deferredSha256: false), throwsA(anything));
      expect(await h.received(), isEmpty);
      expect(h.temp(offer.transferId).existsSync(), isFalse);
      expectIntegrityFailure(offer.transferId);
    });

    test('a tampered resume prefix fails verification on re-read', () async {
      final source = await h.makeFile(3 * _mb + 7);
      final offer = await h.offer(source);
      final partial = h.temp(offer.transferId);
      await partial.parent.create(recursive: true);
      final prefix = (await source.readAsBytes()).sublist(0, 2 * _mb);
      prefix[_mb + 10] ^= 0xff;
      await partial.writeAsBytes(prefix);
      await expectLater(h.send(offer), throwsA(anything));
      expect(await h.received(), isEmpty);
      expectIntegrityFailure(offer.transferId);
    });

    test('an empty file replaces a stale temp file', () async {
      final source = await h.makeFile(0);
      final offer = await h.offer(source);
      final partial = h.temp(offer.transferId);
      await partial.parent.create(recursive: true);
      await partial.writeAsBytes(List<int>.filled(_mb + 3, 7));
      await h.send(offer);
      await expectReceived(source);
      expect(h.receiver.debugTransfer(offer.transferId)?.status, 'Completed');
    });

    test('a failing streamed digest falls back to re-reading the file',
        () async {
      h.receiver.debugFailStreamedDigest(true);
      final source = await h.makeFile(2 * _mb + 9);
      final offer = await h.offer(source);
      await h.send(offer);
      await expectReceived(source);
      expect(h.receiver.debugTransfer(offer.transferId)?.status, 'Completed');
    });

    test('a failing streamed digest still rejects mismatched bytes', () async {
      h.receiver.debugFailStreamedDigest(true);
      final source = await h.makeFile(2 * _mb + 9);
      final other = sha256.convert([4, 5, 6]).toString();
      final offer = await h.offer(source, sha256: other, deferredSha256: false);
      await expectLater(
          h.send(offer, deferredSha256: false), throwsA(anything));
      expect(await h.received(), isEmpty);
      expectIntegrityFailure(offer.transferId);
    });

    test('the file hash is encrypted for a receiver that can read it',
        () async {
      final wire = h.proxy.recorded = <int>[];
      final source = await h.makeFile(2 * _mb + 9);
      final digest = sha256.convert(await source.readAsBytes()).toString();
      await h.send(await h.offer(source));
      expect(await h.received(), hasLength(1));
      expect(latin1.decode(wire), isNot(contains(digest)));
    });

    test('a sender without sealed digests is still accepted', () async {
      final source = await h.makeFile(2 * _mb + 9);
      await h.send(await h.offer(source), sealDigest: false);
      await expectReceived(source);
    });

    test('a recorded request is worth nothing a second time', () async {
      final source = await h.makeFile(10);
      final offer = await h.offer(source);
      Future<int> call(
          String method, String path, Map<String, String> headers) async {
        final client = HttpClient();
        try {
          final request = await client.openUrl(
              method,
              Uri.http('127.0.0.1:${h.proxy.port}', path, {
                'requestId': offer.requestId,
                'transferId': offer.transferId,
              }));
          headers.forEach(request.headers.set);
          final response = await request.close();
          await response.drain<void>();
          return response.statusCode;
        } finally {
          client.close(force: true);
        }
      }

      Map<String, String> auth() => h.receiver.debugAuthHeaders(offer.requestId,
          method: 'GET', path: '/nearby/resume', transferId: offer.transferId);

      final headers = auth();
      expect(await call('GET', '/nearby/resume', headers), HttpStatus.ok);
      expect(
          await call('GET', '/nearby/resume', headers), HttpStatus.forbidden);
      // Nor does it authorize anything but what it was made for.
      expect(await call('PUT', _streamPath, auth()), HttpStatus.forbidden);
      // The session token alone, which older senders use, is not enough.
      expect(
          await call('GET', '/nearby/resume',
              {'x-zap-auth': headers['x-zap-auth']!}),
          HttpStatus.forbidden);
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
