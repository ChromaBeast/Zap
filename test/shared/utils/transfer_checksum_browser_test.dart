@TestOn('browser')
library;

import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';

import '../browser_platform_file.dart';

void main() {
  test(
      'stream-only checksum uses metadata, reports progress, and can send again',
      () async {
    final bytes = Uint8List.fromList(List.generate(140003, (i) => i % 251));
    final source = BrowserPlatformFile(
        size: bytes.length,
        openStream: () => Stream.fromIterable([
              Uint8List.sublistView(bytes, 0, 33001),
              Uint8List.sublistView(bytes, 33001),
            ]));
    final progress = <double>[];
    expect(
        await TransferChecksum.sha256ForPlatformFile(source,
            isolateThresholdBytes: 1, onProgress: progress.add),
        sha256.convert(bytes).toString());
    expect(progress.last, 1);
    expect(progress.every((value) => value > 0 && value <= 1), isTrue);
    final file = await ShareableFile.fromPlatformFile(source);
    expect(await file.openRead(33002).expand((chunk) => chunk).toList(),
        bytes.sublist(33002));
    expect(source.reads, 2);
    expect(source.asyncLengthReads, 0);
  });

  test('checksum refuses a mismatched declared length', () async {
    final source = BrowserPlatformFile(
        size: 2, openStream: () => Stream.value(Uint8List.fromList([1, 2, 3])));
    await expectLater(
        TransferChecksum.sha256ForPlatformFile(source), throwsStateError);
  });
}
