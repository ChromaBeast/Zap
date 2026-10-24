@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/shareable_file.dart';

import '../browser_platform_file.dart';

void main() {
  test('pathless picker metadata never consumes the byte stream', () async {
    final source = BrowserPlatformFile(
        size: 4,
        openStream: () => Stream.value(Uint8List.fromList([1, 2, 3, 4])));
    final file = await ShareableFile.fromPlatformFile(source);
    expect(file.path, isNull);
    expect(file.size, 4);
    expect(source.reads, 0);
    expect(source.asyncLengthReads, 0);
    expect(await file.openRead(2).expand((chunk) => chunk).toList(), [3, 4]);
    expect(
        await file.openRead().expand((chunk) => chunk).toList(), [1, 2, 3, 4]);
    expect(() => file.openRead(-1), throwsRangeError);
    expect(() => file.openRead(5), throwsRangeError);
  });

  test('memory chunks are bounded and resume crosses chunk boundaries',
      () async {
    final bytes = Uint8List.fromList(List.generate(200003, (i) => i % 251));
    final file = await ShareableFile.fromPlatformFile(BrowserPlatformFile(
        size: bytes.length, openStream: () => Stream.value(bytes)));
    final chunks = await file.openRead(70001).toList();
    expect(chunks.every((chunk) => chunk.length <= 64 * 1024), isTrue);
    expect(chunks.expand((chunk) => chunk), bytes.sublist(70001));
  });

  test('unknown size and truncated streams fail instead of empty success',
      () async {
    final unknown =
        BrowserPlatformFile(size: null, openStream: () => const Stream.empty());
    await expectLater(
        ShareableFile.fromPlatformFile(unknown), throwsStateError);
    final short = await ShareableFile.fromPlatformFile(BrowserPlatformFile(
        size: 3, openStream: () => Stream.value(Uint8List(2))));
    await expectLater(short.openRead().drain<void>(), throwsStateError);
    expect(() => ShareableFile(name: 'absent', size: 1).openRead(),
        throwsStateError);
  });
}
