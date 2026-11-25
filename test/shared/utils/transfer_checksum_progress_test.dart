import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';
import 'package:zap/shared/utils/transfer_checksum_isolate.dart';

void main() {
  late Directory directory;
  setUp(() async {
    directory = await Directory.systemTemp.createTemp('zap-hash-progress');
  });
  tearDown(() => directory.delete(recursive: true));

  Future<(File, String)> writeFile(String name, int length) async {
    final bytes = Uint8List.fromList(List.generate(length, (i) => i % 253));
    final file = await File('${directory.path}/$name').writeAsBytes(bytes);
    return (file, await TransferChecksum.sha256ForBytes(bytes));
  }

  void expectMonotonicWithSingleCompletion(List<double> progress) {
    expect(progress.last, 1.0);
    expect(progress.where((p) => p == 1.0), hasLength(1));
    for (var i = 1; i < progress.length; i++) {
      expect(progress[i], greaterThan(progress[i - 1]));
    }
  }

  test('isolate hashing streams monotonic progress before completing',
      () async {
    final (file, expected) = await writeFile('big.bin', 1024 * 1024 + 17);
    final progress = <double>[];
    final digest = await TransferChecksum.sha256ForFilePath(file.path,
        isolateThresholdBytes: 1,
        isolateProgressIntervalBytes: 128 * 1024,
        onProgress: progress.add);
    expect(digest, expected);
    expectMonotonicWithSingleCompletion(progress);
    expect(progress.where((p) => p > 0 && p < 1).length, greaterThan(2));
  });

  test('main-thread hashing reports 1.0 exactly once', () async {
    // An exact multiple of the read chunk size makes the last chunk reach
    // 100% on its own, which used to be reported a second time.
    final (file, expected) = await writeFile('exact.bin', 4 * 64 * 1024);
    final progress = <double>[];
    final digest = await TransferChecksum.sha256ForFilePath(file.path,
        useIsolate: false, onProgress: progress.add);
    expect(digest, expected);
    expectMonotonicWithSingleCompletion(progress);
  });

  test('progress callers populate and reuse the checksum cache', () async {
    final (file, expected) = await writeFile('cached.bin', 300 * 1024);
    final first = <double>[];
    expect(
        await TransferChecksum.sha256ForFilePath(file.path,
            useIsolate: false, onProgress: first.add),
        expected);
    expect(first.length, greaterThan(1));

    final second = <double>[];
    expect(
        await TransferChecksum.sha256ForFilePath(file.path,
            useIsolate: false, onProgress: second.add),
        expected);
    expect(second, [1.0], reason: 'a cache hit skips rehashing');

    final (other, otherExpected) = await writeFile('plain.bin', 200 * 1024);
    expect(await TransferChecksum.sha256ForFilePath(other.path), otherExpected);
    final afterPlain = <double>[];
    expect(
        await TransferChecksum.sha256ForFilePath(other.path,
            onProgress: afterPlain.add),
        otherExpected);
    expect(afterPlain, [1.0]);
  });

  test('progress reporter drops regressions and repeats', () {
    final seen = <double>[];
    final reporter = ChecksumProgressReporter(seen.add)
      ..report(0.2)
      ..report(0.1)
      ..report(0.2)
      ..report(1.0)
      ..reportBytes(5, 0)
      ..report(0.5)
      ..complete()
      ..complete()
      ..report(0.9);
    expect(seen, [0.2, 0.5, 1.0]);
    expect(reporter.isActive, isFalse);
  });
}
