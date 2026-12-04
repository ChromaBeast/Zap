import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'lan_loopback_harness.dart';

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

  List<int> randomBytes(int length) {
    final random = Random(42);
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  group('LAN loopback transfer', () {
    test('delivers a multi-file batch byte for byte', () async {
      final big = randomBytes(9 * 1024 * 1024 + 123); // crosses flush window
      final small = randomBytes(17);

      final sent = await lan.sender.sendFilesToDevice(
        lan.target,
        [await outgoing('big.bin', big), await outgoing('note.txt', small)],
      );

      expect(sent, isTrue);
      expect(await File('${lan.inbox}/big.bin').readAsBytes(), big);
      expect(await File('${lan.inbox}/note.txt').readAsBytes(), small);
      expect(
        lan.sender.activeTransfers.map((t) => t.phase),
        everyElement(TransferUiPhase.completed),
      );
      await lan.receiverReaches(TransferUiPhase.completed);
      expect(lan.tempLeftovers(), isEmpty);
    });

    test('replace policy overwrites the existing file', () async {
      lan.prefs.policy = DuplicateNamePolicy.replace;
      await File('${lan.inbox}/photo.jpg').create(recursive: true);
      await File('${lan.inbox}/photo.jpg').writeAsString('old');

      await lan.sender.sendFilesToDevice(
        lan.target,
        [await outgoing('photo.jpg', 'new'.codeUnits)],
      );

      expect(await File('${lan.inbox}/photo.jpg').readAsString(), 'new');
      expect(File('${lan.inbox}/photo.jpg.zap-backup').existsSync(), isFalse);
    });

    test('skip policy leaves the existing file and keeps the batch going',
        () async {
      lan.prefs.policy = DuplicateNamePolicy.skip;
      await File('${lan.inbox}/photo.jpg').create(recursive: true);
      await File('${lan.inbox}/photo.jpg').writeAsString('old');

      final sent = await lan.sender.sendFilesToDevice(
        lan.target,
        [
          await outgoing('photo.jpg', 'new'.codeUnits),
          await outgoing('notes.txt', 'next'.codeUnits),
        ],
      );

      expect(sent, isTrue);
      expect(await File('${lan.inbox}/photo.jpg').readAsString(), 'old');
      // The receiver used to crash on the skip and drop every later file.
      expect(await File('${lan.inbox}/notes.txt').readAsString(), 'next');
      expect(
        lan.receiver.activeTransfers.map((t) => (t.fileName, t.status)),
        contains(('photo.jpg', 'Skipped')),
      );
    });

    test('a full disk fails the started batch even in silent mode', () async {
      lan.storage.enoughSpace = false;

      await expectLater(
        lan.sender.sendFilesToDevice(
          lan.target,
          [await outgoing('a.bin', randomBytes(64))],
          silentFailure: true,
        ),
        throwsA(isA<LanDirectTransferStartedException>()),
      );

      expect(lan.sender.activeTransfers.single.phase, TransferUiPhase.failed);
      expect(File('${lan.inbox}/a.bin').existsSync(), isFalse);
    });

    test('path-less files are declined before any connection', () async {
      final sent = await lan.sender.sendFilesToDevice(
        lan.target,
        [
          await outgoing('a.bin', randomBytes(8)),
          ShareableFile(name: 'content-uri.jpg', size: 8),
        ],
      );

      expect(sent, isFalse);
      expect(lan.sender.activeTransfers, isEmpty);
      expect(lan.receiver.activeTransfers, isEmpty);
    });
  });

  test('a receiver that vanishes mid-file fails a silent batch', () async {
    // A hand-driven receiver accepts the file, then drops the connection.
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    server.listen((socket) async {
      final peer = RawLanPeer(socket);
      await peer.acceptSender(lan.receiverKey);
      peer.send({'accepted': true, 'senderDeviceId': 'receiver'});
      await peer.read(); // file_offer
      peer.send({'action': 'receive', 'offset': 0});
      await Future<void>.delayed(const Duration(milliseconds: 50));
      socket.destroy();
    });
    final target = lan.targetOn(server.port);
    // Every reconnect hits the same dropping receiver; keep all three retries
    // but skip the production back-off (1s + 3s + 8s).
    lan.sender.retryDelays = const [
      Duration(milliseconds: 10),
      Duration(milliseconds: 10),
      Duration(milliseconds: 10),
    ];

    await expectLater(
      lan.sender.sendFilesToDevice(
        target,
        [await outgoing('movie.mp4', randomBytes(32 * 1024 * 1024))],
        silentFailure: true,
      ),
      throwsA(isA<LanDirectTransferStartedException>()),
    );

    expect(lan.sender.activeTransfers.single.phase, TransferUiPhase.failed);
  });

  group('LAN receiver against a misbehaving sender', () {
    test('checksum mismatch keeps the original under replace policy', () async {
      lan.prefs.policy = DuplicateNamePolicy.replace;
      await File('${lan.inbox}/photo.jpg').create(recursive: true);
      await File('${lan.inbox}/photo.jpg').writeAsString('original');
      final peer = await lan.connectRaw();
      final bytes = 'corrupt'.codeUnits;

      final decision =
          await peer.offer('photo.jpg', bytes, sha256Override: 'f' * 64);
      expect(decision['action'], 'receive');
      peer.socket.add(bytes);
      final result = await peer.read();

      expect(result['status'], 'failed');
      expect(await File('${lan.inbox}/photo.jpg').readAsString(), 'original');
      expect((await lan.receiverReaches(TransferUiPhase.failed)).fileName,
          'photo.jpg');
      expect(lan.tempLeftovers(), isEmpty);
      await peer.socket.close();
    });

    test('a connection dropped mid-file fails the card and cleans up',
        () async {
      final peer = await lan.connectRaw();
      final bytes = randomBytes(4 * 1024 * 1024);

      final decision = await peer.offer('movie.mp4', bytes);
      expect(decision['action'], 'receive');
      peer.socket.add(bytes.sublist(0, bytes.length ~/ 2));
      await peer.socket.flush();
      peer.socket.destroy();

      final failed = await lan.receiverReaches(TransferUiPhase.failed);
      expect(failed.fileName, 'movie.mp4');
      expect(File('${lan.inbox}/movie.mp4').existsSync(), isFalse);
      expect(lan.tempLeftovers(), isEmpty);
    });

    test('an unopenable temp file fails the card instead of hanging', () async {
      // A directory squatting on the partial's path makes the open throw.
      Directory('${lan.inbox}/.zap-temp/raw_locked.bin.part')
          .createSync(recursive: true);
      final peer = await lan.connectRaw();

      final decision = await peer.offer('locked.bin', randomBytes(1024));
      expect(decision['action'], 'receive');
      expect(decision['offset'], 0);

      final failed = await lan.receiverReaches(TransferUiPhase.failed);
      expect(failed.fileName, 'locked.bin');
      expect(File('${lan.inbox}/locked.bin').existsSync(), isFalse);
      peer.socket.destroy();
    });
  });
}
