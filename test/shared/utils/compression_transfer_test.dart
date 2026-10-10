import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/compression_utils.dart';

void main() {
  test('compressible textual payloads round trip byte and streamed transfers',
      () async {
    final payload =
        utf8.encode(List.filled(1000, 'Transfer metadata ☃\n').join());
    final compressed = CompressionUtils.compress(payload);
    expect(CompressionUtils.decompress(compressed), payload);
    expect(CompressionUtils.compressionRatio(payload.length, compressed.length),
        greaterThan(50));
    final chunks = Stream<List<int>>.fromIterable([
      payload.sublist(0, 7),
      payload.sublist(7, 100),
      payload.sublist(100),
    ]);
    final restored = await CompressionUtils.decompressStream(
            CompressionUtils.compressStream(chunks))
        .expand((chunk) => chunk)
        .toList();
    expect(restored, payload);
    expect(CompressionUtils.shouldCompress('README.MD'), isTrue);
    expect(CompressionUtils.shouldCompress('recording.mp4'), isFalse);
    expect(CompressionUtils.shouldCompress('README'), isFalse);
    expect(CompressionUtils.compressionRatio(0, 0), 0);
  });

  test('corrupted gzip input is rejected instead of returning damaged bytes',
      () {
    expect(() => CompressionUtils.decompress([1, 2, 3]), throwsFormatException);
  });
}
