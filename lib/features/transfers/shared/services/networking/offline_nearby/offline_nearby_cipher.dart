import 'dart:typed_data';

/// AES-256-GCM for nearby chunks, with the key supplied per request.
///
/// [encrypt] returns `[nonce, cipherText, mac]` and [decrypt] returns
/// `[plainText]`; a failed tag check completes with
/// `SecretBoxAuthenticationError`. Implemented by the Dart isolate pool and,
/// where the Rust library is bundled, by a native cipher with identical output.
abstract class OfflineNearbyCipher {
  /// True for the Rust implementation, so callers can drop it when the
  /// `disable_native_crypto` kill switch turns on.
  bool get isNative;

  Future<List<Uint8List>> encrypt({
    required Uint8List key,
    required Uint8List bytes,
    required Uint8List nonce,
    required Uint8List aad,
  });

  Future<List<Uint8List>> decrypt({
    required Uint8List key,
    required Uint8List bytes,
    required Uint8List nonce,
    required Uint8List aad,
    required Uint8List mac,
  });

  void dispose();
}
