import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:nearby_connections/nearby_connections.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_payload_message.dart';
import 'package:zap/features/transfers/shared/services/nearby_native_transport_service.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';
import 'package:zap/shared/services/system/storage/storage_health_service.dart';
import 'package:zap/shared/state/zap.dart';

import 'lan_loopback_harness.dart' show LoopbackStorage;
import 'nearby_native_hash_harness.dart';

final _peer = LocalNearbyPeer(
  uid: 'me',
  displayName: 'Peer',
  deviceId: 'peer-device',
  publicKey: 'nearby-native',
  expiresAt: DateTime(2100),
  address: peerId,
  port: 0,
  visibility: 'own_device',
);

const _fast = NearbyNativeTimings(
  hello: Duration(milliseconds: 30),
  digestFloor: Duration(milliseconds: 200),
  promptGather: Duration(milliseconds: 20),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late FakeNearby nearby;
  late FakeCopier copier;
  late TestNative native;
  final content = List<int>.generate(4096, (i) => i % 251);
  final digest = sha256Hex(content);

  setUp(() async {
    dir = await setUpReceiver();
    nearby = FakeNearby();
    copier = FakeCopier();
    native = TestNative(nearby, fileCopier: copier, timings: _fast);
  });
  tearDown(() => tearDownReceiver(dir));

  Future<ShareableFile> outgoingFile() async {
    final file = File('${dir.path}/out.bin')..writeAsBytesSync(content);
    return ShareableFile(
        name: 'out.bin', size: content.length, path: file.path);
  }

  group('sender', () {
    test('defers the checksum for a peer that advertised support', () async {
      nearby.peerSendsHello = true;
      expect(
          await native.sendFilesToPeer(_peer, [await outgoingFile()]), isTrue);
      final sentDigest =
          await waitFor(() => nearby.sentOfType('file_digest').firstOrNull);
      final meta = nearby.sentOfType('file_meta').single;
      expect(meta['hash'], NearbyNativeProtocol.deferredHash);
      expect(meta.containsKey('sha256'), isFalse);
      expect(sentDigest,
          {'type': 'file_digest', 'payloadId': 7, 'sha256': digest});
      expect(nearby.events.where((e) => e != 'hello'),
          ['offer', 'file', 'file_meta', 'file_digest']);
    });

    test('keeps sha256 in file_meta for a peer without the hello', () async {
      expect(
          await native.sendFilesToPeer(_peer, [await outgoingFile()]), isTrue);
      final meta = nearby.sentOfType('file_meta').single;
      expect(meta['sha256'], digest);
      expect(meta.containsKey('hash'), isFalse);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(nearby.sentOfType('file_digest'), isEmpty);
    });
  });

  group('receiver', () {
    late String uri;

    setUp(() async {
      await native.start();
      nearby.initiated(peerId, ConnectionInfo('Peer', 'tok', true));
      uri = (File('${dir.path}/payload.tmp')..writeAsBytesSync(content)).path;
    });

    Map<String, dynamic> meta({String? sha, bool deferred = false}) => {
          'type': 'file_meta',
          'payloadId': 7,
          'transferId': 'tid-7',
          'fileName': 'in.bin',
          'size': content.length,
          if (deferred) 'hash': NearbyNativeProtocol.deferredHash,
          if (sha != null) 'sha256': sha,
          'senderUid': 'me',
          'senderDeviceId': 'peer-device',
        };

    Future<Map<String, dynamic>> result() =>
        waitFor(() => nearby.sentOfType('file_result').firstOrNull);
    File saved() => File('${dir.path}/inbox/in.bin');

    test('waits for a late digest, then saves the verified file', () async {
      await nearby.deliver(meta(deferred: true));
      await nearby.deliverFile(7, uri, content.length);
      await waitFor(() => copier.calls == 1 ? true : null);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(nearby.sentOfType('file_result'), isEmpty);
      await nearby.deliver(NearbyNativeProtocol.digestMessage(7, digest));
      expect((await result())['status'], 'completed');
      expect(saved().readAsBytesSync(), content);
    });

    test('bytes that are not valid text are dropped without failing', () async {
      nearby.received!(
          peerId,
          Payload(
            id: 999,
            type: PayloadType.BYTES,
            bytes: Uint8List.fromList(const [0xff, 0xfe, 0xfd]),
          ));
      await Future<void>.delayed(Duration.zero);
      expect(nearby.sent, isEmpty);

      await nearby.deliver(meta(sha: digest));
      await nearby.deliverFile(7, uri, content.length);
      expect((await result())['status'], 'completed');
    });

    test('a digest that arrived before the payload finished is used', () async {
      await nearby.deliver(meta(deferred: true));
      await nearby.deliver(NearbyNativeProtocol.digestMessage(7, digest));
      await nearby.deliverFile(7, uri, content.length);
      expect((await result())['status'], 'completed');
    });

    test('a mismatched deferred digest fails and keeps nothing', () async {
      await nearby.deliver(meta(deferred: true));
      await nearby.deliverFile(7, uri, content.length);
      await nearby.deliver(NearbyNativeProtocol.digestMessage(7, 'f' * 64));
      final sent = await result();
      expect(sent['status'], 'failed');
      expect(sent['detail'], contains('Checksum verification failed'));
      expect(saved().existsSync(), isFalse);
    });

    test('a digest that never arrives times out and fails', () async {
      await nearby.deliver(meta(deferred: true));
      await nearby.deliverFile(7, uri, content.length);
      final sent = await result();
      expect(sent['status'], 'failed');
      expect(sent['detail'], contains('never confirmed'));
      expect(saved().existsSync(), isFalse);
    });

    test('a sender that could not hash fails the transfer', () async {
      await nearby.deliver(meta(deferred: true));
      await nearby.deliver(NearbyNativeProtocol.digestMessage(7, null));
      await nearby.deliverFile(7, uri, content.length);
      expect((await result())['detail'], contains('could not checksum'));
    });

    test('a digest for a payload it has no meta for is dropped', () async {
      await nearby.deliver(NearbyNativeProtocol.digestMessage(7, digest));
      await nearby.deliver(meta(deferred: true));
      await nearby.deliverFile(7, uri, content.length);
      expect((await result())['detail'], contains('never confirmed'));
    });

    test('cancelling during the digest wait keeps nothing', () async {
      await nearby.deliver(meta(deferred: true));
      await nearby.deliverFile(7, uri, content.length);
      await waitFor(() => copier.calls == 1 ? true : null);
      await native.cancelTransfer(localId('tid-7'));
      await nearby.deliver(NearbyNativeProtocol.digestMessage(7, digest));
      final sent = await result();
      expect(sent['status'], 'failed');
      expect(sent['detail'], contains('cancelled'));
      expect(saved().existsSync(), isFalse);
      expect(
          native.activeTransfers
              .where((t) => t.id == localId('tid-7'))
              .map((t) => t.phase),
          isNot(contains(TransferUiPhase.failed)));
    });

    test('an I/O error after a cancel is not recorded as a failure', () async {
      copier
        ..gate = Completer<void>()
        ..error = const FileSystemException('disk gone');
      await nearby.deliver(meta(sha: digest));
      await nearby.deliverFile(7, uri, content.length);
      await waitFor(() => copier.calls == 1 ? true : null);
      await native.cancelTransfer(localId('tid-7'));
      copier.gate!.complete();
      final sent = await result();
      expect(sent['status'], 'failed');
      expect(sent['detail'], contains('cancelled'));
      expect(
          native.activeTransfers
              .where((t) => t.id == localId('tid-7'))
              .map((t) => t.phase),
          isNot(contains(TransferUiPhase.failed)));
    });

    test('a cancel before the copy starts never copies and discards', () async {
      final storage = Zap.find<StorageHealthService>() as LoopbackStorage;
      storage.hold = Completer<void>();
      await nearby.deliver(meta(sha: digest));
      await nearby.deliverFile(7, uri, content.length);
      await native.cancelTransfer(localId('tid-7'));
      storage.hold!.complete();
      await waitFor(() => copier.discarded.contains(uri) ? true : null);
      expect(copier.calls, 0);
      expect(saved().existsSync(), isFalse);
    });

    test('an old sender with sha256 in file_meta verifies without a digest',
        () async {
      await nearby.deliver(meta(sha: digest));
      await nearby.deliverFile(7, uri, content.length);
      expect((await result())['status'], 'completed');
      expect(saved().readAsBytesSync(), content);
    });

    test('an old sender whose sha256 mismatches still fails', () async {
      await nearby.deliver(meta(sha: '0' * 64));
      await nearby.deliverFile(7, uri, content.length);
      expect((await result())['status'], 'failed');
      expect(saved().existsSync(), isFalse);
    });
  });
}
