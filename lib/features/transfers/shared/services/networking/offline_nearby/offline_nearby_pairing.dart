import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as legacy_crypto;

/// The six-digit code both people compare before an Offline Nearby transfer.
///
/// Both sides add a random nonce to the code, and the sender commits to its
/// nonce before it sees the receiver's. So whoever sits between two devices
/// cannot try key after key until the two screens show the same code: by the
/// time a guess can be checked, both nonces are already fixed.
abstract final class OfflineNearbyPairing {
  static const int nonceBytes = 16;

  static Uint8List newNonce([Random? random]) {
    final rng = random ?? Random.secure();
    return Uint8List.fromList(
      List<int>.generate(nonceBytes, (_) => rng.nextInt(256)),
    );
  }

  static String encodeNonce(List<int> nonce) => base64UrlEncode(nonce);

  /// The decoded nonce, or null when [value] is not one.
  static Uint8List? decodeNonce(Object? value) {
    if (value is! String || value.isEmpty) return null;
    try {
      final bytes = base64Url.decode(value);
      return bytes.length == nonceBytes ? bytes : null;
    } on FormatException {
      return null;
    }
  }

  /// What the sender sends first, so its nonce is fixed but still hidden.
  static String commitment(List<int> senderNonce) {
    final digest = legacy_crypto.sha256.convert([
      ...utf8.encode('zap-nearby-commit-v1|'),
      ...senderNonce,
    ]);
    return base64UrlEncode(digest.bytes);
  }

  static bool commitmentMatches(String? commitment, List<int> senderNonce) {
    if (commitment == null || commitment.isEmpty) return false;
    return constantTimeEquals(
        commitment, OfflineNearbyPairing.commitment(senderNonce));
  }

  /// The code shown on both screens once both nonces are known.
  static String verificationCode(
    List<int> authKey, {
    required String requestId,
    required List<int> senderNonce,
    required List<int> receiverNonce,
  }) {
    final message = BytesBuilder(copy: false)
      ..add(utf8.encode('verify-v2:$requestId'))
      ..addByte(0)
      ..add(senderNonce)
      ..add(receiverNonce);
    final digest = legacy_crypto.Hmac(legacy_crypto.sha256, authKey)
        .convert(message.takeBytes())
        .bytes;
    final value =
        ((digest[0] << 24) | (digest[1] << 16) | (digest[2] << 8) | digest[3]) %
            1000000;
    return value.toString().padLeft(6, '0');
  }

  static const int publicKeyBytes = 32;

  /// The peer's X25519 public key, or null when [value] is not one.
  static Uint8List? decodePublicKey(String value) {
    try {
      final bytes = base64Url.decode(value);
      return bytes.length == publicKeyBytes ? bytes : null;
    } on FormatException {
      return null;
    }
  }

  /// False for the all-zero secret that a low-order public key forces. Anyone
  /// in the middle knows that secret, so both sides would show the same code.
  static bool isUsableSharedSecret(List<int> secret) {
    var bits = 0;
    for (final byte in secret) {
      bits |= byte;
    }
    return secret.length == publicKeyBytes && bits != 0;
  }

  /// Compares two tokens without leaking where they first differ.
  static bool constantTimeEquals(String a, String b) {
    final left = utf8.encode(a);
    final right = utf8.encode(b);
    // Token lengths are public; only their contents must not leak.
    if (left.length != right.length) return false;
    var diff = 0;
    for (var i = 0; i < left.length; i++) {
      diff |= left[i] ^ right[i];
    }
    return diff == 0;
  }
}
