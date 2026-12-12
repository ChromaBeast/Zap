import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_cipher_factory.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_cipher_pool.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_native_cipher.dart';

import '../../../../../../support/native_crypto_test_support.dart';

void main() {
  final keyA = Uint8List.fromList(List<int>.generate(32, (i) => i));
  final keyB = Uint8List.fromList(List<int>.generate(32, (i) => 255 - i));
  final nonce = Uint8List.fromList(List<int>.generate(12, (i) => i * 5));
  final aad = Uint8List.fromList(utf8.encode('transfer-1|chunk-3'));
  final plain =
      Uint8List.fromList(List<int>.generate(100000, (i) => (i * 31) & 0xFF));

  test('factory falls back to the Dart pool', () {
    final missing = createOfflineNearbyCipher(
        allowNative: true, nativeLibraryPath: 'definitely/missing/zap.bin');
    final off = createOfflineNearbyCipher(
        allowNative: false, nativeLibraryPath: nativeCryptoLibraryPath());
    addTearDown(missing.dispose);
    addTearDown(off.dispose);
    expect(missing, isA<OfflineNearbyCipherPool>());
    expect(off, isA<OfflineNearbyCipherPool>());
    expect(missing.isNative, isFalse);
  });

  group('with the native library', () {
    late OfflineNearbyCipher native;
    late OfflineNearbyCipherPool pool;

    setUp(() {
      native = createOfflineNearbyCipher(
          allowNative: true, nativeLibraryPath: nativeCryptoLibraryPath());
      pool = OfflineNearbyCipherPool(workers: 1);
    });

    tearDown(() {
      native.dispose();
      pool.dispose();
    });

    test('is selected and matches the pool byte for byte', () async {
      expect(native, isA<OfflineNearbyNativeCipher>());
      expect(native.isNative, isTrue);
      final a =
          await native.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      final b =
          await pool.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      expect(a.length, 3);
      for (var i = 0; i < 3; i++) {
        expect(a[i], equals(b[i]), reason: 'part $i');
      }
    });

    test('each side opens the other side\'s output', () async {
      final fromNative =
          await native.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      final fromPool =
          await pool.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      final viaPool = await pool.decrypt(
          key: keyA,
          bytes: fromNative[1],
          nonce: nonce,
          aad: aad,
          mac: fromNative[2]);
      final viaNative = await native.decrypt(
          key: keyA,
          bytes: fromPool[1],
          nonce: nonce,
          aad: aad,
          mac: fromPool[2]);
      expect(viaPool.single, equals(plain));
      expect(viaNative.single, equals(plain));
    });

    test('switches keys between requests', () async {
      final a =
          await native.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      final b =
          await native.encrypt(key: keyB, bytes: plain, nonce: nonce, aad: aad);
      final again =
          await native.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      expect(a[1], isNot(equals(b[1])));
      expect(again[1], equals(a[1]));
      expect(
        (await native.decrypt(
                key: keyB, bytes: b[1], nonce: nonce, aad: aad, mac: b[2]))
            .single,
        equals(plain),
      );
    });

    test('fails authentication like the pool', () async {
      final sealed =
          await native.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad);
      final badMac = Uint8List.fromList(sealed[2])..[0] ^= 1;
      for (final cipher in <OfflineNearbyCipher>[native, pool]) {
        await expectLater(
          cipher.decrypt(
              key: keyA, bytes: sealed[1], nonce: nonce, aad: aad, mac: badMac),
          throwsA(isA<SecretBoxAuthenticationError>()),
        );
        await expectLater(
          cipher.decrypt(
              key: keyB,
              bytes: sealed[1],
              nonce: nonce,
              aad: aad,
              mac: sealed[2]),
          throwsA(isA<SecretBoxAuthenticationError>()),
        );
      }
    });

    test('handles empty payloads and rejects use after dispose', () async {
      final sealed = await native.encrypt(
          key: keyA, bytes: Uint8List(0), nonce: nonce, aad: aad);
      expect(sealed[1], isEmpty);
      expect(sealed[2].length, 16);
      expect(
        (await native.decrypt(
                key: keyA,
                bytes: sealed[1],
                nonce: nonce,
                aad: aad,
                mac: sealed[2]))
            .single,
        isEmpty,
      );
      native.dispose();
      await expectLater(
        native.encrypt(key: keyA, bytes: plain, nonce: nonce, aad: aad),
        throwsStateError,
      );
    });
  }, skip: nativeCryptoSkipReason());
}
