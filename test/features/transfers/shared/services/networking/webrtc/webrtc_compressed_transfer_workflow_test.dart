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

const _allFeatures = {webRtcFeatureTrailerHash, webRtcFeatureGzipStream};

final _json = utf8.encode(jsonEncode(List.generate(
    6000,
    (i) => {
          'id': i,
          'name': 'row $i',
          'tags': ['a', 'b', 'c']
        })));

class _Pair {
  _Pair(this.receiver, this.sender, this.channel);
  final TransferHarness receiver;
  final PeerHarness sender;
  final RecordingChannel channel;

  List<Map<String, dynamic>> get sentControl => channel.sent
      .where((m) => !m.isBinary)
      .map((m) => Map<String, dynamic>.from(jsonDecode(m.text) as Map))
      .toList();

  int get wireBytes => channel.sent
      .where((m) => m.isBinary)
      .fold(0, (n, m) => n + m.binary.length);
}

Future<_Pair> _connect({required String senderUid}) async {
  final receiver = TransferHarness();
  await receiver.init();
  final sender = PeerHarness(uid: senderUid);
  final peer = await sender.connect(targetUserId: 'me');
  peer.channel.open();
  // A native channel delivers a fresh buffer per message. Passing the
  // sender's frame object straight through would alias its recycled chunk
  // buffer, which the sender refills while the receiver still holds it.
  peer.channel.respond = (message) => receiver.channel.onMessage!(
      message.isBinary
          ? RTCDataChannelMessage.fromBinary(Uint8List.fromList(message.binary))
          : message);
  receiver.channel.respond = peer.channel.onMessage;
  addTearDown(() async {
    sender.dispose();
    await receiver.dispose();
  });
  return _Pair(receiver, sender, peer.channel);
}

Future<void> _send(_Pair pair, List<int> bytes,
    {String name = 'rows.json', String? sha256}) async {
  pair.receiver.plan(size: bytes.length, name: name);
  final result = await pair.sender.manager
      .sendData(
        name: name,
        size: bytes.length,
        transferId: 'file',
        transferSessionId: 'session',
        sha256: sha256,
        computeSha256: () => Completer<String?>().future,
        createStream: (_) => Stream.fromIterable([
          for (var i = 0; i < bytes.length; i += 50000)
            bytes.sublist(i, (i + 50000).clamp(0, bytes.length)),
        ]),
      )
      .timeout(const Duration(seconds: 10));
  expect(result.isCompleted, isTrue);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('gzip stream plus trailer digest, encrypted, saves the original bytes',
      () async {
    final pair = await _connect(senderUid: 'sender');
    pair.sender.manager.debugSetRemoteTransferFeatures('session', _allFeatures);
    await _send(pair, _json);
    expect(pair.wireBytes, lessThan(_json.length ~/ 3));
    expect(
        pair.sender.manager.debugEvents
            .firstWhere((e) => e.stage == 'metadata_sent')
            .data['compressed'],
        isTrue);
    expect(
        await File('${pair.receiver.directory.path}/rows.json').readAsBytes(),
        _json);
    expect(pair.receiver.manager.debugEvents.map((e) => e.stage),
        contains('receive_finalize_saved'));
  });

  test('gzip stream with a metadata digest reports wireBytes in end', () async {
    final pair = await _connect(senderUid: 'me');
    pair.sender.manager.debugSetRemoteTransferFeatures('session', _allFeatures);
    await _send(pair, _json, sha256: sha256.convert(_json).toString());
    final metadata =
        pair.sentControl.firstWhere((m) => m['type'] == 'metadata');
    expect(metadata['streamCompression'], 'gzip');
    expect(metadata['compressed'], isFalse);
    expect(metadata['size'], _json.length);
    final end = pair.sentControl.firstWhere((m) => m['type'] == 'end');
    expect(end['wireBytes'], pair.wireBytes);
    expect(end.containsKey('sha256'), isFalse);
    expect(
        await File('${pair.receiver.directory.path}/rows.json').readAsBytes(),
        _json);
  });

  test('peers without gzipStream, and binary types, are sent uncompressed',
      () async {
    final pair = await _connect(senderUid: 'me');
    pair.sender.manager
        .debugSetRemoteTransferFeatures('session', {webRtcFeatureTrailerHash});
    await _send(pair, _json);
    expect(pair.wireBytes, _json.length);
    expect(
        pair.sentControl
            .firstWhere((m) => m['type'] == 'metadata')
            .containsKey('streamCompression'),
        isFalse);
  });

  test('an image is never compressed even for a capable peer', () async {
    final pair = await _connect(senderUid: 'me');
    pair.sender.manager.debugSetRemoteTransferFeatures('session', _allFeatures);
    await _send(pair, _json, name: 'photo.jpg');
    expect(pair.wireBytes, _json.length);
  });

  test('a receiver refuses an unknown stream encoding', () async {
    final harness = TransferHarness();
    await harness.init();
    addTearDown(harness.dispose);
    harness.channel.receive({
      'type': 'metadata',
      'id': 'file',
      'name': 'file.txt',
      'size': 10,
      'compressed': false,
      'streamCompression': 'brotli',
    });
    await harness.waitForMessage('reject');
  });

  group('send window adapts to the measured drain rate', () {
    late TransferHarness harness;
    Timer? drain;
    setUp(() async {
      harness = TransferHarness();
      await harness.init();
    });
    tearDown(() async {
      drain?.cancel();
      await harness.dispose();
    });

    Future<List<int>> sendDraining({
      required int size,
      required int bytesPer5ms,
    }) async {
      final channel = harness.channel;
      drain = Timer.periodic(const Duration(milliseconds: 5), (_) {
        channel.bufferedAmount =
            (channel.bufferedAmount - bytesPer5ms).clamp(0, 1 << 40);
      });
      channel.respond = (RTCDataChannelMessage message) {
        if (message.isBinary) {
          channel.bufferedAmount += message.binary.length;
          return;
        }
        final type = (jsonDecode(message.text) as Map)['type'];
        if (type == 'metadata') {
          channel.receive({'type': 'accept', 'offset': 0});
        } else if (type == 'end') {
          channel.receive({
            'type': 'receive_finalized',
            'id': 'file',
            'status': 'completed'
          });
        }
      };
      await harness.manager
          .sendData(
            name: 'clip.mp4',
            size: size,
            transferId: 'file',
            transferSessionId: 'session',
            createStream: (_) => Stream.value(List.filled(size, 7)),
          )
          .timeout(const Duration(seconds: 20));
      return harness.manager.debugEvents
          .where((e) => e.stage == 'send_progress')
          .map((e) => e.data['highWaterMark'])
          .whereType<int>()
          .toList();
    }

    const initial = 4 * 1024 * 1024; // balanced profile

    test('up on a fast link', () async {
      final marks = await sendDraining(size: 24 << 20, bytesPer5ms: 2 << 20);
      expect(marks, isNotEmpty);
      expect(marks.last, greaterThan(initial));
    });

    test('down on a slow relay', () async {
      final marks = await sendDraining(size: 8 << 20, bytesPer5ms: 40 << 10);
      expect(marks, isNotEmpty);
      expect(marks.last, lessThan(initial));
    });
  });
}
