import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/signaling/webrtc_signaling_models.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';

import 'peer_test_support.dart';
import 'transfer_workflow_support.dart';

const _trailerCapable = {webRtcFeatureTrailerHash};

List<Map<String, dynamic>> _controlMessages(RecordingChannel channel) =>
    channel.sent
        .where((m) => !m.isBinary)
        .map((m) => Map<String, dynamic>.from(jsonDecode(m.text) as Map))
        .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('receiver', () {
    late TransferHarness harness;
    setUp(() async {
      harness = TransferHarness();
      await harness.init();
    });
    tearDown(() => harness.dispose());

    Future<Map<String, dynamic>> receive(
      List<int> bytes, {
      required Map<String, dynamic> end,
      bool hashInEnd = true,
      String? metadataChecksum,
    }) async {
      harness.plan(size: bytes.length);
      harness.channel.receive({
        'type': 'metadata',
        'id': 'file',
        'name': 'file.txt',
        'size': bytes.length,
        'compressed': false,
        if (hashInEnd) 'hashInEnd': true,
        if (metadataChecksum != null) 'sha256': metadataChecksum,
      });
      await harness.waitForMessage('accept');
      harness.channel.onMessage!(
          RTCDataChannelMessage.fromBinary(Uint8List.fromList(bytes)));
      harness.channel.receive(end);
      return harness.waitForMessage('receive_finalized');
    }

    test('verifies the digest carried by end', () async {
      final bytes = utf8.encode('trailer verified');
      final result = await receive(bytes, end: {
        'type': 'end',
        'sha256': sha256.convert(bytes).toString(),
      });
      expect(result['status'], 'completed');
      expect(await File('${harness.directory.path}/file.txt').readAsBytes(),
          bytes);
    });

    test('a wrong digest in end fails the file like a metadata mismatch',
        () async {
      final bytes = utf8.encode('trailer tampered');
      final result = await receive(bytes, end: {
        'type': 'end',
        'sha256': sha256.convert([0]).toString(),
      });
      expect(result['status'], 'failed');
      expect(result['detail'], 'The file failed integrity verification.');
      expect(File('${harness.directory.path}/file.txt').existsSync(), isFalse);
      expect(harness.manager.debugEvents.map((e) => e.stage),
          contains('receive_finalize_checksum_failed'));
    });

    test('a missing trailer digest fails instead of passing unverified',
        () async {
      final result =
          await receive(utf8.encode('no digest'), end: {'type': 'end'});
      expect(result['status'], 'failed');
      expect(harness.manager.debugEvents.map((e) => e.stage),
          contains('receive_trailer_digest_missing'));
    });

    test('an older sender with a metadata digest and a bare end still verifies',
        () async {
      final bytes = utf8.encode('legacy sender');
      final result = await receive(
        bytes,
        hashInEnd: false,
        metadataChecksum: sha256.convert(bytes).toString(),
        end: {'type': 'end'},
      );
      expect(result['status'], 'completed');
    });
  });

  group('sender', () {
    late TransferHarness harness;
    setUp(() async {
      harness = TransferHarness();
      await harness.init();
    });
    tearDown(() => harness.dispose());

    void reply({int offset = 0, void Function(RTCDataChannelMessage)? onAny}) {
      harness.channel.respond = (message) {
        onAny?.call(message);
        if (message.isBinary) return;
        final data = jsonDecode(message.text) as Map;
        if (data['type'] == 'metadata') {
          harness.channel.receive({'type': 'accept', 'offset': offset});
        } else if (data['type'] == 'end') {
          harness.channel.receive({
            'type': 'receive_finalized',
            'id': 'file',
            'status': 'completed',
          });
        }
      };
    }

    Future<void> send(List<int> bytes,
            {required Future<String?> Function() computeSha256}) =>
        harness.manager
            .sendData(
              name: 'file.txt',
              size: bytes.length,
              transferId: 'file',
              transferSessionId: 'session',
              computeSha256: computeSha256,
              createStream: (offset) => Stream.value(bytes.sublist(offset)),
            )
            .timeout(const Duration(seconds: 5));

    test('a capable peer gets hashInEnd and the streamed digest in end',
        () async {
      harness.manager
          .debugSetRemoteTransferFeatures('session', _trailerCapable);
      reply();
      final bytes = List.generate(300000, (i) => i % 241);
      // Never completes: the send must not wait for a pre-hash at offset 0.
      final never = Completer<String?>();
      await send(bytes, computeSha256: () => never.future);
      final messages = _controlMessages(harness.channel);
      final metadata = messages.firstWhere((m) => m['type'] == 'metadata');
      expect(metadata['hashInEnd'], isTrue);
      expect(metadata.containsKey('sha256'), isFalse);
      expect(messages.firstWhere((m) => m['type'] == 'end')['sha256'],
          sha256.convert(bytes).toString());
    });

    test('a peer without the feature gets the pre-hash in metadata', () async {
      reply();
      final bytes = utf8.encode('legacy receiver');
      final digest = sha256.convert(bytes).toString();
      var calls = 0;
      await send(bytes, computeSha256: () async {
        calls++;
        return digest;
      });
      final messages = _controlMessages(harness.channel);
      final metadata = messages.firstWhere((m) => m['type'] == 'metadata');
      expect(calls, 1);
      expect(metadata['sha256'], digest);
      expect(metadata.containsKey('hashInEnd'), isFalse);
      expect(messages.firstWhere((m) => m['type'] == 'end'), {'type': 'end'});
    });

    test('a resumed send hashes the whole file beside the first bytes',
        () async {
      harness.manager
          .debugSetRemoteTransferFeatures('session', _trailerCapable);
      final bytes = List.generate(4096, (i) => i % 199);
      final digest = sha256.convert(bytes).toString();
      final wholeFile = Completer<String?>();
      // The background hash only finishes once a byte has gone out, so a send
      // that waited for it before streaming would time out.
      reply(
        offset: 1000,
        onAny: (message) {
          if (message.isBinary && !wholeFile.isCompleted) {
            wholeFile.complete(digest);
          }
        },
      );
      var calls = 0;
      await send(bytes, computeSha256: () {
        calls++;
        return wholeFile.future;
      });
      expect(calls, 1);
      expect(
          harness.channel.sent.where((m) => m.isBinary).expand((m) => m.binary),
          bytes.sublist(1000));
      expect(
          _controlMessages(harness.channel)
              .firstWhere((m) => m['type'] == 'end')['sha256'],
          digest);
    });
  });

  test('capable sender to capable receiver verifies end to end, encrypted',
      () async {
    final receiver = TransferHarness();
    await receiver.init();
    final sender = PeerHarness(uid: 'sender');
    final sendingPeer = await sender.connect(targetUserId: 'me');
    sendingPeer.channel.open();
    sendingPeer.channel.respond = receiver.channel.onMessage;
    receiver.channel.respond = sendingPeer.channel.onMessage;
    addTearDown(() async {
      sender.dispose();
      await receiver.dispose();
    });
    sender.manager.debugSetRemoteTransferFeatures('session', _trailerCapable);
    final content = utf8.encode('Private trailer contents ' * 2000);
    receiver.plan(size: content.length);
    final finalization = await sender.manager.sendData(
      name: 'file.txt',
      size: content.length,
      transferId: 'file',
      transferSessionId: 'session',
      computeSha256: () => Completer<String?>().future,
      createStream: (_) => Stream.value(content),
    );
    expect(finalization.isCompleted, isTrue);
    final end = _controlMessages(sendingPeer.channel)
        .firstWhere((m) => m['type'] == 'end');
    // The digest travels sealed under the transfer key, like the metadata.
    expect(end.containsKey('sha256'), isFalse);
    expect(end['trailer'], isA<Map>());
    expect(await File('${receiver.directory.path}/file.txt').readAsBytes(),
        content);
    expect(receiver.manager.debugEvents.map((e) => e.stage),
        contains('receive_finalize_saved'));
  });

  test('a resent file never reuses the sealed trailer nonce', () async {
    final receiver = TransferHarness();
    await receiver.init();
    final sender = PeerHarness(uid: 'sender');
    final sendingPeer = await sender.connect(targetUserId: 'me');
    sendingPeer.channel.open();
    sendingPeer.channel.respond = receiver.channel.onMessage;
    receiver.channel.respond = sendingPeer.channel.onMessage;
    addTearDown(() async {
      sender.dispose();
      await receiver.dispose();
    });
    sender.manager.debugSetRemoteTransferFeatures('session', _trailerCapable);
    final content = utf8.encode('Resent trailer contents ' * 2000);
    for (var attempt = 0; attempt < 2; attempt++) {
      receiver.plan(size: content.length);
      await sender.manager.sendData(
        name: 'file.txt',
        size: content.length,
        transferId: 'file',
        transferSessionId: 'session',
        computeSha256: () => Completer<String?>().future,
        createStream: (_) => Stream.value(content),
      );
    }
    final nonces = _controlMessages(sendingPeer.channel)
        .where((m) => m['type'] == 'end' && m['trailer'] is Map)
        .map((m) => (m['trailer'] as Map)['nonce'])
        .toList();
    expect(nonces, hasLength(2));
    expect(nonces.first, isNot(nonces.last),
        reason: 'the same key and context must not seal with the same nonce');
  });
}
