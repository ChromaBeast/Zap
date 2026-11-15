import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'lan_loopback_harness.dart';

/// Protocol v2: the sender hashes while sending and delivers the digest in a
/// `file_trailer` frame, and still talks to v1 peers in both directions.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LanLoopback lan;

  setUp(() async => lan = await LanLoopback.start());
  tearDown(() async => lan.dispose());

  Future<ShareableFile> outgoing(String name, List<int> bytes) async {
    final file = File('${lan.directory.path}/outbox/$name');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    return ShareableFile(name: name, size: bytes.length, path: file.path);
  }

  Future<RawLanPeer> connect(Map<String, Object?> hello) async {
    final socket = await Socket.connect(InternetAddress.loopbackIPv4, lan.port);
    final peer = RawLanPeer(socket);
    peer.send({
      'type': 'hello',
      'senderUid': ownerUid,
      'senderDeviceId': 'sender',
      'targetDeviceId': 'receiver',
      ...hello,
    });
    return peer;
  }

  test('a v1 sender is answered as v1', () async {
    final peer = await connect({'version': 1});
    final hello = await peer.read();
    expect(hello['accepted'], isTrue);
    expect(hello['version'], 1);
    await peer.socket.close();
  });

  test('a sender offering v2 is answered with v2', () async {
    final peer = await connect({'version': 1, 'maxVersion': 2});
    expect((await peer.read())['version'], 2);
    await peer.socket.close();
  });

  test('the real sender uses the trailer and the file arrives intact',
      () async {
    final bytes = List<int>.generate(3 * 1024 * 1024 + 7, (i) => i * 31);
    final sent = await lan.sender.sendFilesToDevice(
        lan.target, [await outgoing('clip.mov', bytes)]);

    expect(sent, isTrue);
    expect(await File('${lan.inbox}/clip.mov').readAsBytes(),
        Uint8List.fromList(bytes));
    expect(lan.tempLeftovers(), isEmpty);
  });

  test('a wrong trailer digest fails the file and keeps the original',
      () async {
    await File('${lan.inbox}/photo.jpg').create(recursive: true);
    await File('${lan.inbox}/photo.jpg').writeAsString('original');
    final peer = await connect({'version': 1, 'maxVersion': 2});
    await peer.read();
    final bytes = 'corrupt'.codeUnits;

    peer.send({
      'type': 'file_offer',
      'transferId': 'raw_photo',
      'fileName': 'photo.jpg',
      'size': bytes.length,
      'hash': 'trailer',
    });
    expect((await peer.read())['action'], 'receive');
    peer.socket.add(bytes);
    peer.send({'type': 'file_trailer', 'sha256': 'f' * 64});
    final result = await peer.read();

    expect(result['status'], 'failed');
    expect(await File('${lan.inbox}/photo.jpg').readAsString(), 'original');
    await lan.receiverReaches(TransferUiPhase.failed);
    expect(lan.tempLeftovers(), isEmpty);
    await peer.socket.close();
  });

  test('a missing trailer fails the file', () async {
    final peer = await connect({'version': 1, 'maxVersion': 2});
    await peer.read();
    final bytes = 'payload'.codeUnits;

    peer.send({
      'type': 'file_offer',
      'transferId': 'raw_note',
      'fileName': 'note.txt',
      'size': bytes.length,
      'hash': 'trailer',
    });
    await peer.read();
    peer.socket.add(bytes);
    peer.send({'type': 'batch_complete'});

    await lan.receiverReaches(TransferUiPhase.failed);
    expect(File('${lan.inbox}/note.txt').existsSync(), isFalse);
    expect(lan.tempLeftovers(), isEmpty);
    await peer.socket.close();
  });

  test('the sender pre-hashes for a v1 receiver', () async {
    // An old receiver: accepts only hello version 1 and never echoes a version.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final offer = Completer<Map<String, dynamic>>();
    server.listen((socket) {
      final peer = RawLanPeer(socket);
      () async {
        final hello = await peer.read();
        expect(hello['version'], 1);
        peer.send({'accepted': true, 'senderDeviceId': 'receiver'});
        final frame = await peer.read();
        offer.complete(frame);
        peer.send({'action': 'skip', 'detail': 'old receiver'});
        await peer.read(); // batch_complete
        await socket.close();
      }();
    });

    final bytes = utf8.encode('hello old receiver');
    await lan.sender.sendFilesToDevice(
        lan.targetOn(server.port), [await outgoing('old.txt', bytes)]);

    final frame = await offer.future;
    expect(frame['hash'], isNull);
    expect(frame['sha256'], sha256.convert(bytes).toString());
    await server.close();
  });
}
