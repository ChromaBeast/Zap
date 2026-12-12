import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_pool.dart';

/// Tamper-resistance guards for the AES-256-GCM chunk cipher pool: corrupted
/// ciphertext, wrong keys/nonces/AAD, and truncated frames must fail loudly,
/// never decrypt to silent garbage. Wire frame is
/// `[uint32 BE plainSize][16B MAC][ct]`; worker errors surface as StateError.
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

  test('flipping any bit in ciphertext or MAC fails authentication', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(pool.dispose);

    final plain = randomBytes(600);
    final nonce = nonceFor(1);
    final aad = aadFor('tid', 1, 600, 8192);
    final frame = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonce,
      aad: aad,
    );

    Uint8List flipped(int index) {
      final copy = Uint8List.fromList(frame);
      copy[index] ^= 0x01;
      return copy;
    }

    // One tampered byte deep in the ciphertext…
    await expectLater(
      pool.decryptFrame(
          frame: flipped(frame.length - 1), nonce: nonce, aad: aad),
      throwsStateError,
    );
    // …and one in the MAC tag itself.
    await expectLater(
      pool.decryptFrame(frame: flipped(10), nonce: nonce, aad: aad),
      throwsStateError,
    );
  });

  test('wrong key, wrong nonce, or wrong AAD never yields plaintext', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(pool.dispose);

    final plain = randomBytes(300);
    final frame = await pool.encryptFrame(
      plainChunk: plain,
      nonce: nonceFor(2),
      aad: aadFor('tid', 2, 300, 1024),
    );

    final otherKey =
        Uint8List.fromList(List<int>.generate(32, (i) => i ^ 0xAB));
    final wrongKeyPool =
        WebRTCChunkCipherPool(keyBytes: otherKey, workerCount: 1);
    addTearDown(wrongKeyPool.dispose);

    await expectLater(
      wrongKeyPool.decryptFrame(
        frame: frame,
        nonce: nonceFor(2),
        aad: aadFor('tid', 2, 300, 1024),
      ),
      throwsStateError,
    );
    await expectLater(
      pool.decryptFrame(
        frame: frame,
        nonce: nonceFor(9),
        aad: aadFor('tid', 2, 300, 1024),
      ),
      throwsStateError,
    );
    // AAD mismatch is what blocks replaying a chunk at another offset/transfer.
    await expectLater(
      pool.decryptFrame(
        frame: frame,
        nonce: nonceFor(2),
        aad: aadFor('other-tid', 2, 300, 1024),
      ),
      throwsStateError,
    );
  });

  test('truncated frames are rejected before decryption', () async {
    final pool = WebRTCChunkCipherPool(keyBytes: key, workerCount: 1);
    addTearDown(pool.dispose);

    final frame = await pool.encryptFrame(
      plainChunk: randomBytes(64),
      nonce: nonceFor(0),
      aad: aadFor('tid', 0, 64, 128),
    );

    for (final cut in [0, 3, 19]) {
      await expectLater(
        pool.decryptFrame(
          frame: Uint8List.sublistView(frame, 0, cut),
          nonce: nonceFor(0),
          aad: aadFor('tid', 0, 64, 128),
        ),
        throwsStateError,
        reason: 'frame truncated to $cut bytes must fail',
      );
    }
  });
}
