import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/transfer/receive/verified_file_replace.dart';

void main() {
  late Directory dir;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zap_verified_replace');
  });

  tearDown(() async {
    if (await dir.exists()) await dir.delete(recursive: true);
  });

  String sha(String text) => sha256.convert(utf8.encode(text)).toString();

  test('checksum mismatch keeps the file it would have replaced', () async {
    final existing = File('${dir.path}/photo.jpg')..writeAsStringSync('old');
    final temp = File('${dir.path}/t.part')..writeAsStringSync('corrupt');

    await expectLater(
      replaceWithVerifiedFile(
        tempPath: temp.path,
        finalPath: existing.path,
        expectedSha256: sha('new'),
      ),
      throwsStateError,
    );

    expect(existing.readAsStringSync(), 'old');
    expect(File('${existing.path}.zap-backup').existsSync(), isFalse);
  });

  test('verified file replaces the destination and drops the backup', () async {
    final existing = File('${dir.path}/photo.jpg')..writeAsStringSync('old');
    final temp = File('${dir.path}/t.part')..writeAsStringSync('new');

    final saved = await replaceWithVerifiedFile(
      tempPath: temp.path,
      finalPath: existing.path,
      expectedSha256: sha('new'),
    );

    expect(File(saved).readAsStringSync(), 'new');
    expect(temp.existsSync(), isFalse);
    expect(File('${existing.path}.zap-backup').existsSync(), isFalse);
  });

  test('a precomputed digest is trusted without re-reading the file', () async {
    final existing = File('${dir.path}/photo.jpg')..writeAsStringSync('old');
    final temp = File('${dir.path}/t.part')..writeAsStringSync('new');

    await expectLater(
      replaceWithVerifiedFile(
        tempPath: temp.path,
        finalPath: existing.path,
        expectedSha256: sha('new'),
        actualSha256: sha('tampered'),
      ),
      throwsStateError,
    );
    expect(existing.readAsStringSync(), 'old');
  });
}
