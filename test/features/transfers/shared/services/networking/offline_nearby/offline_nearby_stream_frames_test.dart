import 'dart:isolate';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_stream_frames.dart';

const _hugeFrames = 1 << 52;

void _sendHugeBodyLength(SendPort port) =>
    port.send(NearbyStreamFraming.bodyLength(
        fileSize: _hugeFrames,
        chunkSize: 1,
        startChunk: 0,
        digestTrailer: true));

void main() {
  Stream<List<int>> slices(List<int> bytes, int size) async* {
    for (var i = 0; i < bytes.length; i += size) {
      yield bytes.sublist(i, i + size > bytes.length ? bytes.length : i + size);
    }
  }

  Future<List<Uint8List>> read(
      Stream<List<int>> body, List<int> lengths) async {
    final frames = <Uint8List>[];
    await readNearbyFrames(
      body,
      count: lengths.length,
      lengthOf: (i) => lengths[i],
      onFrame: (i, frame) async => frames.add(frame),
    );
    return frames;
  }

  final bytes = List<int>.generate(100, (i) => i);

  test('splits frames regardless of how the network slices the body', () async {
    for (final size in [1, 7, 30, 100, 500]) {
      final frames = await read(slices(bytes, size), [28, 60, 12]);
      expect(frames.map((f) => f.length), [28, 60, 12]);
      expect(frames.expand((f) => f).toList(), bytes);
    }
  });

  test('rejects truncated and oversized bodies', () async {
    await expectLater(
        read(slices(bytes, 9), [28, 60, 13]), throwsA(isA<FormatException>()));
    await expectLater(
        read(slices(bytes, 9), [28, 60, 11]), throwsA(isA<FormatException>()));
  });

  test('body length matches the encoded frames', () {
    const chunk = 1024;
    expect(
      NearbyStreamFraming.bodyLength(
          fileSize: 2500, chunkSize: chunk, startChunk: 1, digestTrailer: true),
      NearbyStreamFraming.frameLength(1024) +
          NearbyStreamFraming.frameLength(452) +
          NearbyStreamFraming.digestTrailerLength,
    );
    expect(
      NearbyStreamFraming.bodyLength(
          fileSize: 0, chunkSize: chunk, startChunk: 0, digestTrailer: false),
      NearbyStreamFraming.frameLength(0),
    );
  });

  test('body length of a huge declared size is computed, not looped', () async {
    final port = ReceivePort();
    // In an isolate, because a loop over this many chunks would never return.
    final isolate = await Isolate.spawn(_sendHugeBodyLength, port.sendPort);
    try {
      expect(
        await port.first.timeout(const Duration(seconds: 20)),
        _hugeFrames * NearbyStreamFraming.frameLength(1) +
            NearbyStreamFraming.digestTrailerLength,
      );
    } finally {
      isolate.kill(priority: Isolate.immediate);
      port.close();
    }
  });

  test('a sealed digest frame is as long as the plain trailer', () {
    expect(
        NearbyStreamFraming.frameLength(NearbyStreamFraming.sealedDigestLength),
        NearbyStreamFraming.digestTrailerLength);
  });

  test('frame round trips nonce, cipher text and mac', () {
    final frame = NearbyStreamFraming.encodeFrame(
        List.filled(12, 1), [9, 8, 7], List.filled(16, 2));
    final parts = NearbyStreamFraming.decodeFrame(frame);
    expect(parts.nonce, List.filled(12, 1));
    expect(parts.cipherText, [9, 8, 7]);
    expect(parts.mac, List.filled(16, 2));
  });
}
