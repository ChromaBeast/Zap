@Timeout(Duration(minutes: 3))
@Skip(
    'Manual benchmark, not a correctness test; run with '
    '--run-skipped: see the doc comment below')
library;

import 'dart:convert';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_pool.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_native_chunk_cipher.dart';

import '../../../../../../support/native_crypto_test_support.dart';

/// Measures the two AES-256-GCM chunk paths the WebRTC transfer has used, so the
/// throughput claims behind the cipher pool are reproducible without a device.
///
/// Baseline is the shipped-then-replaced shape: one `Isolate.run` per chunk, a
/// fresh `SecretKey` handed in each time, and the async `AesGcm` API — which on
/// the Dart VM always resolves to the pure-Dart implementation, so every chunk
/// paid an isolate spawn plus a fresh AES key expansion.
///
/// Run with:
///   flutter test test/features/transfers/shared/services/networking/webrtc/webrtc_chunk_cipher_benchmark_test.dart -r expanded
void main() {
  const chunkSize = 256 * 1024;
  const chunkCount = 16;
  const totalBytes = chunkSize * chunkCount;
  const transferId = 'bench-transfer';
  const fileSize = totalBytes;

  final keyBytes = Uint8List.fromList(
    List<int>.generate(32, (i) => (i * 7 + 11) & 0xFF),
  );
  final plainChunks = List<Uint8List>.generate(
    chunkCount,
    (index) => Uint8List.fromList(
      List<int>.generate(chunkSize, (i) => (i + index) & 0xFF),
    ),
  );

  Uint8List nonceFor(int chunkIndex) {
    final nonce = Uint8List(12);
    ByteData.sublistView(nonce).setUint32(8, chunkIndex, Endian.big);
    return nonce;
  }

  Uint8List aadFor(int chunkIndex, int plainSize) => utf8.encoder
      .convert('$transferId|$chunkIndex|$plainSize|$fileSize');

  String rate(int bytes, Duration elapsed) {
    final seconds = elapsed.inMicroseconds / Duration.microsecondsPerSecond;
    if (seconds <= 0) return 'n/a';
    final mbPerSecond = bytes / (1024 * 1024) / seconds;
    return '${mbPerSecond.toStringAsFixed(1)} MB/s '
        '(${elapsed.inMilliseconds} ms for ${bytes ~/ (1024 * 1024)} MB)';
  }

  test('cipher pool round-trips every chunk and reports throughput', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: keyBytes, workerCount: 4);
    addTearDown(pool.dispose);

    // Warm-up: the first frame per worker pays the AES key expansion that the
    // rest of the transfer then reuses, and that is exactly the cost being
    // amortized, so it must not land inside the measured window.
    await Future.wait(<Future<Uint8List>>[
      for (var i = 0; i < pool.concurrency; i++)
        pool.encryptFrame(
          plainChunk: plainChunks[0],
          nonce: nonceFor(0),
          aad: aadFor(0, chunkSize),
        ),
    ]);

    final encryptWatch = Stopwatch()..start();
    final frames = await Future.wait(<Future<Uint8List>>[
      for (var i = 0; i < chunkCount; i++)
        pool.encryptFrame(
          plainChunk: plainChunks[i],
          nonce: nonceFor(i),
          aad: aadFor(i, chunkSize),
        ),
    ]);
    encryptWatch.stop();

    final decryptWatch = Stopwatch()..start();
    final plains = await Future.wait(<Future<Uint8List>>[
      for (var i = 0; i < chunkCount; i++)
        pool.decryptFrame(
          frame: frames[i],
          nonce: nonceFor(i),
          aad: aadFor(i, chunkSize),
        ),
    ]);
    decryptWatch.stop();

    for (var i = 0; i < chunkCount; i++) {
      expect(plains[i], equals(plainChunks[i]), reason: 'chunk $i round-trip');
    }
    // 4-byte length header + 16-byte tag, then the ciphertext.
    expect(frames.first.length, chunkSize + 20);
    expect(
      ByteData.sublistView(frames.first, 0, 4).getUint32(0, Endian.big),
      chunkSize,
    );

    // ignore: avoid_print
    print('pool(${pool.concurrency} workers) '
        'encrypt: ${rate(totalBytes, encryptWatch.elapsed)}');
    // ignore: avoid_print
    print('pool(${pool.concurrency} workers) '
        'decrypt: ${rate(totalBytes, decryptWatch.elapsed)}');
  });

  test('native (Rust) cipher reports throughput', () async {
    final native = WebRTCNativeChunkCipher.tryCreate(keyBytes,
        libraryPath: nativeCryptoLibraryPath())!;
    addTearDown(native.dispose);

    final encryptWatch = Stopwatch()..start();
    final frames = <Uint8List>[
      for (var i = 0; i < chunkCount; i++)
        await native.encryptFrame(
          plainChunk: plainChunks[i],
          nonce: nonceFor(i),
          aad: aadFor(i, chunkSize),
        ),
    ];
    encryptWatch.stop();

    final decryptWatch = Stopwatch()..start();
    final plains = <Uint8List>[
      for (var i = 0; i < chunkCount; i++)
        await native.decryptFrame(
          frame: frames[i],
          nonce: nonceFor(i),
          aad: aadFor(i, chunkSize),
        ),
    ];
    decryptWatch.stop();

    for (var i = 0; i < chunkCount; i++) {
      expect(plains[i], equals(plainChunks[i]), reason: 'chunk $i round-trip');
    }
    // ignore: avoid_print
    print('native (1 isolate) encrypt: '
        '${rate(totalBytes, encryptWatch.elapsed)}');
    // ignore: avoid_print
    print('native (1 isolate) decrypt: '
        '${rate(totalBytes, decryptWatch.elapsed)}');
  }, skip: nativeCryptoSkipReason());

  test('per-chunk Isolate.run baseline reports throughput', () async {
    final encryptWatch = Stopwatch()..start();
    final boxes = <SecretBox>[];
    for (var i = 0; i < chunkCount; i++) {
      final plainChunk = plainChunks[i];
      final nonce = nonceFor(i);
      final aad = aadFor(i, chunkSize);
      boxes.add(await Isolate.run(() async {
        final algorithm = AesGcm.with256bits();
        return algorithm.encrypt(
          plainChunk,
          secretKey: SecretKey(keyBytes),
          nonce: nonce,
          aad: aad,
        );
      }));
    }
    encryptWatch.stop();

    final decryptWatch = Stopwatch()..start();
    for (var i = 0; i < chunkCount; i++) {
      final box = boxes[i];
      final aad = aadFor(i, chunkSize);
      final plain = await Isolate.run(() async {
        final algorithm = AesGcm.with256bits();
        return algorithm.decrypt(
          box,
          secretKey: SecretKey(keyBytes),
          aad: aad,
        );
      });
      expect(plain, equals(plainChunks[i]), reason: 'chunk $i round-trip');
    }
    decryptWatch.stop();

    // ignore: avoid_print
    print('per-chunk Isolate.run encrypt: '
        '${rate(totalBytes, encryptWatch.elapsed)}');
    // ignore: avoid_print
    print('per-chunk Isolate.run decrypt: '
        '${rate(totalBytes, decryptWatch.elapsed)}');
  });
}
