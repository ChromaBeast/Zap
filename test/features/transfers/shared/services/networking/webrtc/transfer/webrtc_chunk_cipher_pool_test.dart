import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_pool.dart';

/// Correctness guards for the AES-256-GCM chunk cipher pool behind the WebRTC
/// transfer path. Wire frame everywhere is `[uint32 BE plainSize][16B MAC][ct]`.
void main() {
  final key = Uint8List.fromList(List<int>.generate(32, (i) => i * 13 + 5));
  final rng = Random(20260824);

  Uint8List randomBytes(int length) =>
      Uint8List.fromList(List<int>.generate(length, (_) => rng.nextInt(256)));

  Uint8List nonceFor(int chunkIndex) {
    final nonce = Uint8List(12);
    ByteData.sublistView(nonce).setUint32(8, chunkIndex, Endian.big);
    return nonce;
  }

  Uint8List aadFor(
          String transferId, int chunkIndex, int plainSize, int fileSize) =>
      Uint8List.fromList(
          '$transferId|$chunkIndex|$plainSize|$fileSize'.codeUnits);

  Future<Uint8List> roundtrip(
    WebRTCChunkCipherPool pool,
    Uint8List plain,
    int chunkIndex,
  ) async {
    final nonce = nonceFor(chunkIndex);
    final aad = aadFor('tid', chunkIndex, plain.length, 1 << 20);
    final frame = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonce,
      aad: aad,
    );
    return pool.decryptFrame(frame: frame, nonce: nonce, aad: aad);
  }

  test('round-trips payloads of varied sizes including boundaries', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 2);
    addTearDown(pool.dispose);

    const sizes = [0, 1, 15, 16, 17, 255, 4096, 65537, 256 * 1024];
    for (final size in sizes) {
      final plain = randomBytes(size);
      final decrypted = await roundtrip(pool, plain, size);
      expect(decrypted, equals(plain), reason: 'size $size round-trip');
    }
  });

  test('frames carry the documented layout: u32 BE size, 16-byte MAC',
      () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(pool.dispose);

    final plain = randomBytes(1234);
    final frame = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonceFor(7),
      aad: aadFor('tid', 7, plain.length, 9999),
    );

    expect(frame.length, plain.length + 20);
    expect(
      ByteData.sublistView(frame, 0, 4).getUint32(0, Endian.big),
      plain.length,
    );
    // Ciphertext must differ from plaintext (actual encryption happened).
    expect(
      Uint8List.sublistView(frame, 20),
      isNot(equals(plain)),
    );
  });

  test('empty plaintext produces a header-plus-MAC-only frame', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(pool.dispose);

    final frame = await pool.encryptFrame(
      plainChunk: Uint8List(0),
      nonce: nonceFor(0),
      aad: aadFor('tid', 0, 0, 0),
    );
    expect(frame.length, 20);
    final plain = await pool.decryptFrame(
      frame: frame,
      nonce: nonceFor(0),
      aad: aadFor('tid', 0, 0, 0),
    );
    expect(plain, isEmpty);
  });

  test('same inputs are deterministic; a different nonce changes the frame',
      () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(pool.dispose);

    final plain = randomBytes(512);
    final aad = aadFor('tid', 3, 512, 4096);
    final first = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonceFor(3),
      aad: aad,
    );
    final second = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonceFor(3),
      aad: aad,
    );
    final otherNonce = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonceFor(4),
      aad: aad,
    );

    // Caller-supplied nonce: identical nonce must reproduce the exact frame.
    expect(second, equals(first));
    expect(otherNonce, isNot(equals(first)));
  });

  test('decryption succeeds regardless of completion order', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 4);
    addTearDown(pool.dispose);

    const count = 12;
    final plains = List<Uint8List>.generate(count, randomBytes);
    final frames = await Future.wait(<Future<Uint8List>>[
      for (var i = 0; i < count; i++)
        pool.encryptFrame(
          plainChunk: plains[i],
          nonce: nonceFor(i),
          aad: aadFor('tid', i, plains[i].length, count),
        ),
    ]);

    // Interleave decryptions out of order; each result must match its own
    // input because nonce/AAD bind the frame to its position.
    final order = [for (var i = count - 1; i >= 0; i--) i];
    final decrypted = <int, Uint8List>{};
    await Future.wait(<Future<void>>[
      for (final i in order)
        pool
            .decryptFrame(
              frame: frames[i],
              nonce: nonceFor(i),
              aad: aadFor('tid', i, plains[i].length, count),
            )
            .then((bytes) => decrypted[i] = bytes),
    ]);
    for (var i = 0; i < count; i++) {
      expect(decrypted[i], equals(plains[i]), reason: 'chunk $i');
    }
  });

  test('a fresh pool with the same key decrypts frames it did not encrypt',
      () async {
    final sender = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(sender.dispose);
    final receiver = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(receiver.dispose);

    final plain = randomBytes(2048);
    final frame = await sender.encryptFrame(
      plainChunk: plain,
      nonce: nonceFor(5),
      aad: aadFor('tid', 5, 2048, 2048),
    );
    final decrypted = await receiver.decryptFrame(
      frame: frame,
      nonce: nonceFor(5),
      aad: aadFor('tid', 5, 2048, 2048),
    );
    expect(decrypted, equals(plain));
  });

  test('worker count is clamped and reported', () {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 0);
    addTearDown(pool.dispose);
    expect(pool.concurrency, 1);

    final multi = WebRTCChunkCipherPool(keyBytes: key, workerCount: 3);
    addTearDown(multi.dispose);
    expect(multi.concurrency, 3);
  });

  test('dispose fails in-flight and later requests immediately', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    final plain = randomBytes(1024);
    // Warm the handshake so the request below is genuinely queued.
    await roundtrip(pool, plain, 0);

    final inFlight = [
      for (var i = 0; i < 4; i++)
        pool.encryptFrame(
          plainChunk: plain,
          nonce: nonceFor(i + 1),
          aad: aadFor('tid', i + 1, 1024, 8192),
        ),
    ];
    pool.dispose();
    pool.dispose(); // idempotent

    for (final request in inFlight) {
      await expectLater(request, throwsStateError);
    }
    // Synchronous throw: pass a thunk, not an eagerly evaluated call.
    expect(
      () => pool.encryptFrame(
        plainChunk: plain,
        nonce: nonceFor(9),
        aad: aadFor('tid', 9, 1024, 8192),
      ),
      throwsStateError,
    );
  });
}
