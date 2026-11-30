@Timeout(Duration(minutes: 3))
@Skip('Manual benchmark; run with --run-skipped and -r expanded')
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_cipher_factory.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_cipher_pool.dart';
import 'package:zap/shared/native/native_sha256.dart';

import '../../support/native_crypto_test_support.dart';

/// Throughput of the Rust SHA-256 and nearby AES-GCM against the Dart paths
/// they replace, on 64 MiB of data in 1 MiB chunks (the nearby chunk size).
void main() {
  const chunk = 1024 * 1024;
  const chunks = 64;
  final data = List<Uint8List>.generate(
      chunks,
      (c) => Uint8List.fromList(
          List<int>.generate(chunk, (i) => (i * 7 + c) & 0xFF)));
  final lib = nativeCryptoLibraryPath();

  String rate(Duration elapsed) {
    final s = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    return '${(chunks / s).toStringAsFixed(1)} MB/s '
        '(${elapsed.inMilliseconds} ms for $chunks MB)';
  }

  test('SHA-256: package:crypto vs Rust', () {
    // Both APIs fall back to Dart silently; never report a Dart run as Rust.
    final probe = NativeSha256.tryCreate(libraryPath: lib);
    expect(probe, isNotNull, reason: 'Rust library failed to load');
    probe!.dispose();
    final dartWatch = Stopwatch()..start();
    final dartSink = _Sink();
    final dartIn = sha256.startChunkedConversion(dartSink);
    for (final c in data) {
      dartIn.add(c);
    }
    dartIn.close();
    dartWatch.stop();

    final nativeWatch = Stopwatch()..start();
    final nativeSink = _Sink();
    final nativeIn =
        startSha256Conversion(nativeSink, allowNative: true, libraryPath: lib);
    for (final c in data) {
      nativeIn.add(c);
    }
    nativeIn.close();
    nativeWatch.stop();

    expect(nativeSink.value, dartSink.value);
    // ignore: avoid_print
    print('sha256 package:crypto: ${rate(dartWatch.elapsed)}');
    // ignore: avoid_print
    print('sha256 Rust:           ${rate(nativeWatch.elapsed)}');
  }, skip: nativeCryptoSkipReason());

  test('nearby AES-GCM: Dart pool (2 isolates) vs Rust', () async {
    final key = Uint8List.fromList(List<int>.generate(32, (i) => i));
    final aad = Uint8List.fromList(utf8.encode('bench'));
    Uint8List nonce(int i) =>
        Uint8List(12)..buffer.asByteData().setUint32(8, i);

    Future<Duration> run(OfflineNearbyCipher cipher) async {
      // Warm-up spawns the pool's isolates outside the measured window.
      await cipher.encrypt(key: key, bytes: data[0], nonce: nonce(0), aad: aad);
      final watch = Stopwatch()..start();
      final sealed = await Future.wait([
        for (var i = 0; i < chunks; i++)
          cipher.encrypt(key: key, bytes: data[i], nonce: nonce(i), aad: aad),
      ]);
      await Future.wait([
        for (var i = 0; i < chunks; i++)
          cipher.decrypt(
              key: key, bytes: sealed[i][1], nonce: nonce(i), aad: aad,
              mac: sealed[i][2]),
      ]);
      watch.stop();
      cipher.dispose();
      return watch.elapsed;
    }

    final nativeCipher =
        createOfflineNearbyCipher(allowNative: true, nativeLibraryPath: lib);
    expect(nativeCipher.isNative, isTrue, reason: 'Rust library failed to load');
    final pool = await run(OfflineNearbyCipherPool());
    final native = await run(nativeCipher);
    // ignore: avoid_print
    print('nearby encrypt+decrypt Dart pool: ${rate(pool)}');
    // ignore: avoid_print
    print('nearby encrypt+decrypt Rust:      ${rate(native)}');
  }, skip: nativeCryptoSkipReason());
}

class _Sink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) => value = data;

  @override
  void close() {}
}
