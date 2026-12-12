import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/lan_direct_transport_service.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/receive_preferences_service.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_ui_phase.dart';

import 'lan_loopback_harness.dart';

/// Protocol v3 bundles, parallel connections, and resumable partials.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late LanLoopback lan;

  setUp(() async => lan = await LanLoopback.start());
  tearDown(() async => lan.dispose());

  List<int> bytesOf(int length, int seed) {
    final random = Random(seed);
    return List<int>.generate(length, (_) => random.nextInt(256));
  }

  Future<ShareableFile> outgoing(String name, List<int> bytes) async {
    final file = File('${lan.directory.path}/outbox/$name');
    await file.create(recursive: true);
    await file.writeAsBytes(bytes);
    return ShareableFile(
        name: name.split('/').last,
        size: bytes.length,
        path: file.path,
        relativePath: name);
  }

  group('bundles and parallel connections', () {
    test('many small files and large ones all arrive intact', () async {
      final contents = <String, List<int>>{
        for (var i = 0; i < 150; i++) 'small/f$i.txt': bytesOf(100 + i, i),
        'big1.bin': bytesOf(3 * 1024 * 1024, 1001),
        'big2.bin': bytesOf(2 * 1024 * 1024 + 5, 1002),
      };
      final files = [
        for (final entry in contents.entries)
          await outgoing(entry.key, entry.value),
      ];

      final sent = await lan.sender.sendFilesToDevice(lan.target, files);

      expect(sent, isTrue);
      for (final entry in contents.entries) {
        expect(
            await File('${lan.inbox}/${entry.key}').readAsBytes(), entry.value,
            reason: entry.key);
      }
      expect(
        lan.sender.activeTransfers.map((t) => t.phase),
        everyElement(TransferUiPhase.completed),
      );
      expect(lan.sender.activeTransfers, hasLength(contents.length));
      expect(lan.tempLeftovers(), isEmpty);
    });

    test('a skipped file inside a bundle does not stop the rest', () async {
      lan.prefs.policy = DuplicateNamePolicy.skip;
      await File('${lan.inbox}/b.txt').create(recursive: true);
      await File('${lan.inbox}/b.txt').writeAsString('keep me');

      final sent = await lan.sender.sendFilesToDevice(lan.target, [
        await outgoing('a.txt', 'one'.codeUnits),
        await outgoing('b.txt', 'two'.codeUnits),
        await outgoing('c.txt', 'three'.codeUnits),
      ]);

      expect(sent, isTrue);
      expect(await File('${lan.inbox}/a.txt').readAsString(), 'one');
      expect(await File('${lan.inbox}/b.txt').readAsString(), 'keep me');
      expect(await File('${lan.inbox}/c.txt').readAsString(), 'three');
    });

    test('a wrong digest in a bundle trailer fails only that file', () async {
      final peer = await lan.connectRaw();
      final good = 'good'.codeUnits;
      final bad = 'bad!'.codeUnits;
      peer.send({
        'type': 'bundle_offer',
        'files': [
          {
            'transferId': 'g',
            'fileName': 'g.txt',
            'size': good.length,
            'hash': 'trailer'
          },
          {
            'transferId': 'b',
            'fileName': 'b.txt',
            'size': bad.length,
            'hash': 'trailer'
          },
        ],
      });
      final decision = await peer.read();
      expect(decision['type'], 'bundle_decision');
      expect([for (final d in decision['decisions']) d['action']],
          ['receive', 'receive']);
      peer.socket
        ..add(good)
        ..add(bad);
      peer.send({
        'type': 'bundle_trailer',
        'sha256': [sha256.convert(good).toString(), 'f' * 64],
      });
      final result = await peer.read();

      expect([for (final r in result['results']) r['status']],
          ['completed', 'failed']);
      expect(await File('${lan.inbox}/g.txt').readAsString(), 'good');
      expect(File('${lan.inbox}/b.txt').existsSync(), isFalse);
      expect(lan.tempLeftovers(), isEmpty);
      await peer.socket.close();
    });
  });

  group('resume', () {
    final key = 'ab' * 20;

    Map<String, Object?> offer(String id, List<int> bytes) => {
          'type': 'file_offer',
          'transferId': id,
          'fileName': 'movie.mp4',
          'size': bytes.length,
          'hash': 'trailer',
          'resumeKey': key,
        };

    test('a dropped resumable file continues from the kept partial', () async {
      final bytes = bytesOf(3 * 1024 * 1024, 7);
      final half = bytes.length ~/ 2;

      final first = await lan.connectRaw();
      first.send(offer('attempt1', bytes));
      expect((await first.read())['offset'], 0);
      first.socket.add(bytes.sublist(0, half));
      await first.socket.flush();
      first.socket.destroy();
      await lan.receiverReaches(TransferUiPhase.failed);
      expect(lan.tempLeftovers(), ['r_sender_$key.part']);

      final second = await lan.connectRaw();
      second.send(offer('attempt2', bytes));
      final decision = await second.read();
      expect(decision['action'], 'receive');
      // Only whole read chunks reach disk before the drop.
      final offset = decision['offset'] as int;
      expect(offset, greaterThan(0));
      expect(offset, lessThanOrEqualTo(half));
      second.socket.add(bytes.sublist(offset));
      second.send({
        'type': 'file_trailer',
        'sha256': sha256.convert(bytes).toString(),
      });

      expect((await second.read())['status'], 'completed');
      expect(await File('${lan.inbox}/movie.mp4').readAsBytes(), bytes);
      expect(lan.tempLeftovers(), isEmpty);
      await second.socket.close();
    });

    test('a resumed file with a wrong digest is discarded', () async {
      final bytes = bytesOf(2 * 1024 * 1024, 9);
      const kept = 1024 * 1024;
      final first = await lan.connectRaw();
      first.send(offer('attempt1', bytes));
      await first.read();
      first.socket.add(bytes.sublist(0, kept + 1000));
      await first.socket.flush();
      first.socket.destroy();
      await lan.receiverReaches(TransferUiPhase.failed);

      final second = await lan.connectRaw();
      second.send(offer('attempt2', bytes));
      expect((await second.read())['offset'], kept);
      second.socket.add(List<int>.filled(bytes.length - kept, 0));
      second.send({
        'type': 'file_trailer',
        'sha256': sha256.convert(bytes).toString(),
      });

      expect((await second.read())['status'], 'failed');
      expect(File('${lan.inbox}/movie.mp4').existsSync(), isFalse);
      expect(lan.tempLeftovers(), isEmpty);
      await second.socket.close();
    });

    test('the sender continues from the offset the receiver asks for',
        () async {
      final bytes = bytesOf(2 * 1024 * 1024 + 11, 3);
      const offset = 123457;
      final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
      final received = Completer<(Map<String, dynamic>, List<int>, String)>();
      server.listen((socket) {
        final peer = RawLanPeer(socket);
        () async {
          await peer.acceptSender(lan.receiverKey);
          peer.send({
            'accepted': true,
            'senderDeviceId': 'receiver',
            'version': 2,
          });
          final frame = await peer.read();
          peer.send({'action': 'receive', 'offset': offset});
          final body = await peer.readRaw(bytes.length - offset);
          final trailer = await peer.read();
          received.complete((frame, body, trailer['sha256'] as String));
          peer.send({'status': 'completed'});
          await peer.read(); // batch_complete
          await socket.close();
        }();
      });

      await lan.sender.sendFilesToDevice(
          lan.targetOn(server.port), [await outgoing('resume.bin', bytes)]);

      final (frame, body, digest) = await received.future;
      expect(frame['resumeKey'], matches(RegExp(r'^[0-9a-f]{40}$')));
      expect(body, bytes.sublist(offset));
      expect(digest, sha256.convert(bytes).toString());
      await server.close();
    });
  });
}
