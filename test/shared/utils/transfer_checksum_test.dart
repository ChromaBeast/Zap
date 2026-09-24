import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/shared/utils/transfer_checksum.dart';

void main() {
  group('TransferChecksum', () {
    test('sha256ForBytes produces correct hex string for known input', () async {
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
        expect(results[0], await TransferChecksum.sha256ForBytes(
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
