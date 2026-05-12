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
  });
}
