import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import '../test_platform_file.dart';

void main() {
  test(
      'streamed and isolated checksums match across chunk boundaries with progress',
      () async {
    final directory = await Directory.systemTemp.createTemp('zap-hash-isolate');
    addTearDown(() => directory.delete(recursive: true));
    final bytes = Uint8List.fromList(List.generate(150001, (i) => i % 251));
    final file = await File('${directory.path}/data.bin').writeAsBytes(bytes);
    final expected = await TransferChecksum.sha256ForBytes(bytes);
    final progress = <double>[];
    expect(
        await TransferChecksum.sha256ForShareableFile(
            ShareableFile(
                name: 'data.bin', size: bytes.length, path: file.path),
            useIsolate: false,
            onProgress: progress.add),
        expected);
    expect(progress.last, 1);
    expect(progress.every((p) => p > 0 && p <= 1), isTrue);
    final isolatedProgress = <double>[];
    expect(
        await TransferChecksum.sha256ForFilePath(file.path,
            isolateThresholdBytes: 1, onProgress: isolatedProgress.add),
        expected);
    expect(isolatedProgress.last, 1);
    expect(
        await TransferChecksum.sha256ForPlatformFile(TestPlatformFile(
            name: 'data.bin', size: bytes.length, bytes: bytes)),
        expected);
    expect(
        await TransferChecksum.sha256ForPlatformFile(TestPlatformFile(
            name: 'data.bin', size: bytes.length, path: file.path)),
        expected);
    expect(
        await TransferChecksum.sha256ForShareableFile(ShareableFile(
            name: 'memory',
            size: bytes.length,
            platformFile: TestPlatformFile(
                name: 'memory', size: bytes.length, bytes: bytes))),
        expected);
    expect(
        await TransferChecksum.sha256ForShareableFile(
            ShareableFile(name: 'missing', size: 0)),
        isNull);
  });

  test('changing a file while reporting checksum progress is rejected',
      () async {
    final directory =
        await Directory.systemTemp.createTemp('zap-hash-mutation');
    addTearDown(() => directory.delete(recursive: true));
    // Several read chunks, so progress fires while hashing is under way.
    final file = await File('${directory.path}/payload')
        .writeAsString('original' * 32 * 1024);
    var changed = false;
    await expectLater(
        TransferChecksum.sha256ForFilePath(file.path, useIsolate: false,
            onProgress: (_) {
          if (!changed) {
            changed = true;
            file.writeAsStringSync('different payload');
          }
        }),
        throwsStateError);
  });

  group('TransferChecksum', () {
    test('sha256ForBytes produces correct hex string for known input',
        () async {
      // Known SHA256 for "hello" is:
      // 2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824
      final bytes = Uint8List.fromList([104, 101, 108, 108, 111]); // "hello"

      final result = await TransferChecksum.sha256ForBytes(bytes);

      expect(
        result,
        '2cf24dba5fb0a30e26e83b2ac5b9e29e1b161e5c1fa7425e73043362938b9824',
      );
    });

    test('sha256ForBytes produces correct hash for empty bytes', () async {
      // Known SHA256 for empty string is:
      // e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855
      final bytes = Uint8List(0);

      final result = await TransferChecksum.sha256ForBytes(bytes);

      expect(
        result,
        'e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855',
      );
    });

    test('shares hashes and invalidates when file metadata changes', () async {
      final directory = await Directory.systemTemp.createTemp('zap-hash-test-');
      try {
        final file = File('${directory.path}/payload.txt');
        await file.writeAsString('hello');
        final results = await Future.wait([
          TransferChecksum.sha256ForFilePath(file.path),
          TransferChecksum.sha256ForFilePath(file.path),
        ]);
        expect(results[0], results[1]);
        expect(
            results[0],
            await TransferChecksum.sha256ForBytes(
              Uint8List.fromList('hello'.codeUnits),
            ));

        await file.writeAsString('changed contents');
        final changed = await TransferChecksum.sha256ForFilePath(file.path);
        expect(changed, isNot(results[0]));
        await file.delete();
        expect(await TransferChecksum.sha256ForFilePath(file.path), isNull);
      } finally {
        await directory.delete(recursive: true);
      }
    });
  });
}
