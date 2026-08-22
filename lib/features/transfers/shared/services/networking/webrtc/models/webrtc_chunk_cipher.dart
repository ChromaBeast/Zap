import 'dart:typed_data';

/// The chunk-crypto surface the WebRTC transfer path depends on.
///
/// Declared separately from its isolate-pool implementation so that
/// [WebRTCAppLayerCryptoState] — and anything else in the model layer — can hold
/// a reference without importing `dart:isolate`, which does not compile for web.
///
/// Both methods operate on the wire frame
/// `[uint32 BE plainSize][16-byte MAC][cipherText]`; the implementation does the
/// framing so callers never copy the ciphertext or MAC out separately.
abstract class WebRTCChunkCipher {
  /// How many frames this implementation can process in parallel. Callers size
  /// their in-flight window from it so every worker stays busy without queueing
  /// more chunks in memory than can actually be worked on.
  int get concurrency;

  /// Encrypts [plainChunk] and returns a complete wire frame.
  Future<Uint8List> encryptFrame({
    required Uint8List plainChunk,
    required Uint8List nonce,
    required Uint8List aad,
  });

  /// Verifies and decrypts a complete wire [frame], returning the plaintext.
  Future<Uint8List> decryptFrame({
    required Uint8List frame,
    required Uint8List nonce,
    required Uint8List aad,
  });

  /// Releases backing resources. Requests still in flight complete with an
  /// error.
  void dispose();
}
