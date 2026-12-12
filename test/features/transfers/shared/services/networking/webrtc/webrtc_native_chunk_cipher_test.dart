import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_pool.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_native_chunk_cipher.dart';

import '../../../../../../support/native_crypto_test_support.dart';

void main() {
  final keyBytes = Uint8List.fromList(List<int>.generate(32, (i) => i * 3));
  final plain = Uint8List.fromList(List<int>.generate(70000, (i) => i & 0xFF));

  Uint8List nonceFor(int index) {
    final nonce = Uint8List(12);
    ByteData.sublistView(nonce).setUint32(8, index, Endian.big);
    return nonce;
  }

  Uint8List aadFor(int index) =>
      utf8.encoder.convert('t|$index|${plain.length}|${plain.length}');

  test('returns null when the library is missing', () {
    expect(
      WebRTCNativeChunkCipher.tryCreate(keyBytes,
          libraryPath: 'definitely/missing/zap_crypto.bin'),
      isNull,
    );
  });

  group('with the native library', () {
    late WebRTCNativeChunkCipher native;
    late WebRTCChunkCipherPool pool;

    setUp(() {
      native = WebRTCNativeChunkCipher.tryCreate(keyBytes,
          libraryPath: nativeCryptoLibraryPath())!;
      pool = WebRTCChunkCipherPool(keyBytes: keyBytes, workerCount: 1);
    });

    tearDown(() {
      native.dispose();
      pool.dispose();
    });

    test('rejects keys that are not 32 bytes', () {
      expect(
        WebRTCNativeChunkCipher.tryCreate(Uint8List(16),
            libraryPath: nativeCryptoLibraryPath()),
        isNull,
      );
    });

    test('frames are byte-identical to the Dart pool', () async {
      final fromNative = await native.encryptFrame(
          plainChunk: plain, nonce: nonceFor(5), aad: aadFor(5));
      final fromPool = await pool.encryptFrame(
          plainChunk: plain, nonce: nonceFor(5), aad: aadFor(5));
      expect(fromNative, equals(fromPool));
    });

    test('each side opens the other side\'s frames', () async {
      final nativeFrame = await native.encryptFrame(
          plainChunk: plain, nonce: nonceFor(1), aad: aadFor(1));
      final poolFrame = await pool.encryptFrame(
          plainChunk: plain, nonce: nonceFor(2), aad: aadFor(2));
      expect(
        await pool.decryptFrame(
            frame: nativeFrame, nonce: nonceFor(1), aad: aadFor(1)),
        equals(plain),
      );
      expect(
        await native.decryptFrame(
            frame: poolFrame, nonce: nonceFor(2), aad: aadFor(2)),
        equals(plain),
      );
    });

    test('round-trips an empty chunk', () async {
      final frame = await native.encryptFrame(
          plainChunk: Uint8List(0), nonce: nonceFor(0), aad: aadFor(0));
      expect(frame.length, 20);
      expect(
        await native.decryptFrame(
            frame: frame, nonce: nonceFor(0), aad: aadFor(0)),
        isEmpty,
      );
    });

    test('rejects tampered frames, wrong AAD and short frames', () async {
      final frame = await native.encryptFrame(
          plainChunk: plain, nonce: nonceFor(3), aad: aadFor(3));
      final tampered = Uint8List.fromList(frame)..[100] ^= 1;
      await expectLater(
        native.decryptFrame(
            frame: tampered, nonce: nonceFor(3), aad: aadFor(3)),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        native.decryptFrame(frame: frame, nonce: nonceFor(3), aad: aadFor(4)),
        throwsA(isA<StateError>()),
      );
      await expectLater(
        native.decryptFrame(
            frame: Uint8List(10), nonce: nonceFor(3), aad: aadFor(3)),
        throwsA(isA<StateError>()),
      );
    });

    test('rejects bad nonces and use after dispose', () async {
      await expectLater(
        native.encryptFrame(
            plainChunk: plain, nonce: Uint8List(8), aad: aadFor(0)),
        throwsArgumentError,
      );
      native.dispose();
      await expectLater(
        native.encryptFrame(
            plainChunk: plain, nonce: nonceFor(0), aad: aadFor(0)),
        throwsStateError,
      );
    });
  }, skip: nativeCryptoSkipReason());
}
