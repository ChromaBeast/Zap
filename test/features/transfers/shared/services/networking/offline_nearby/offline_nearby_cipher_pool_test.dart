import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:cryptography/cryptography.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_cipher_pool.dart';

void main() {
  test('reuses workers while preserving AES-GCM round trips', () async {
    final pool = OfflineNearbyCipherPool();
    final key = Uint8List(32);
    final nonce = Uint8List(12);
    final aad = Uint8List.fromList([1, 2, 3]);
    try {
      for (var i = 0; i < 4; i++) {
        nonce[0] = i;
        final bytes = Uint8List.fromList([i, i + 1, i + 2]);
        final encrypted = await pool.encrypt(
          key: key,
          bytes: bytes,
          nonce: nonce,
          aad: aad,
        );
        final decrypted = await pool.decrypt(
          key: key,
          bytes: encrypted[1],
          nonce: encrypted[0],
          aad: aad,
          mac: encrypted[2],
        );
        expect(decrypted.single, bytes);
        final damaged = Uint8List.fromList(encrypted[1]);
        damaged[0] ^= 1;
        await expectLater(
          pool.decrypt(
              key: key,
              bytes: damaged,
              nonce: encrypted[0],
              aad: aad,
              mac: encrypted[2]),
          throwsA(isA<SecretBoxAuthenticationError>()),
        );
      }
    } finally {
      pool.dispose();
    }
  });
}
