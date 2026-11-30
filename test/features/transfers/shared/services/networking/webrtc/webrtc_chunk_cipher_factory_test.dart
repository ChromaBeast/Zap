import 'dart:typed_data';

import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_factory.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_pool.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_native_chunk_cipher.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_native_cipher_kill_switch.dart';

import 'native_crypto_test_support.dart';

class _FakeRemoteConfig extends Fake implements FirebaseRemoteConfig {
  _FakeRemoteConfig({this.disabled = false, this.throws = false});

  final bool disabled;
  final bool throws;

  @override
  bool getBool(String key) {
    if (throws) throw StateError('not activated');
    return key == disableNativeChunkCipherKey && disabled;
  }
}

void main() {
  final keyBytes = Uint8List.fromList(List<int>.generate(32, (i) => i));

  group('createWebRTCChunkCipher', () {
    test('falls back to the Dart pool when the library is missing', () {
      final cipher = createWebRTCChunkCipher(
        keyBytes: keyBytes,
        workerCount: 2,
        nativeLibraryPath: 'definitely/missing/zap_crypto.bin',
      );
      addTearDown(cipher.dispose);
      expect(cipher, isA<WebRTCChunkCipherPool>());
      expect(cipher.concurrency, 2);
    });

    test('uses the native cipher when allowed and available', () {
      final cipher = createWebRTCChunkCipher(
        keyBytes: keyBytes,
        workerCount: 2,
        nativeLibraryPath: nativeCryptoLibraryPath(),
      );
      addTearDown(cipher.dispose);
      expect(cipher, isA<WebRTCNativeChunkCipher>());
    }, skip: nativeCryptoSkipReason());

    test('uses the pool when native is switched off', () {
      final cipher = createWebRTCChunkCipher(
        keyBytes: keyBytes,
        workerCount: 1,
        allowNative: false,
        nativeLibraryPath: nativeCryptoLibraryPath(),
      );
      addTearDown(cipher.dispose);
      expect(cipher, isA<WebRTCChunkCipherPool>());
    });
  });

  group('nativeChunkCipherAllowed', () {
    test('is allowed by default and when the flag is false', () {
      expect(nativeChunkCipherAllowed(), isTrue); // Firebase not initialised
      expect(nativeChunkCipherAllowed(remoteConfig: _FakeRemoteConfig()), isTrue);
    });

    test('is blocked when the Remote Config flag is set', () {
      expect(
        nativeChunkCipherAllowed(
            remoteConfig: _FakeRemoteConfig(disabled: true)),
        isFalse,
      );
    });

    test('fails open when Remote Config throws', () {
      expect(
        nativeChunkCipherAllowed(remoteConfig: _FakeRemoteConfig(throws: true)),
        isTrue,
      );
    });
  });
}
