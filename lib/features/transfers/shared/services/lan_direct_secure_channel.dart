import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';
import 'dart:typed_data';

import 'package:crypto/crypto.dart' as legacy_crypto;
import 'package:cryptography/cryptography.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/models/webrtc_chunk_cipher.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/transfer/webrtc_chunk_cipher_factory.dart';
import 'package:zap/shared/native/native_crypto_kill_switch.dart';

export 'lan_direct_records.dart';

/// Authentication and encryption for LAN Direct sockets.
///
/// Each hosting device holds a random [newKey] that only its own account can
/// read (it is published under the owner-only device record). A sender proves
/// it knows that key, the receiver proves the same back, and both derive one
/// AES-GCM key per direction from it and the two handshake nonces. Nothing a
/// device on the same Wi-Fi can observe (the mDNS record, the hello) lets it
/// pass either proof.
abstract final class LanDirectAuth {
  static const int keyBytes = 32;
  static const int nonceBytes = 16;

  static const String receiverLabel = 'zap-lan-direct-receiver-v1';
  static const String senderLabel = 'zap-lan-direct-sender-v1';

  static Uint8List newKey([Random? random]) => _randomBytes(keyBytes, random);

  static Uint8List newNonce([Random? random]) =>
      _randomBytes(nonceBytes, random);

  static Uint8List _randomBytes(int length, Random? random) {
    final rng = random ?? Random.secure();
    return Uint8List.fromList(
      List<int>.generate(length, (_) => rng.nextInt(256)),
    );
  }

  /// The decoded key, or null when [value] is not a well-formed key.
  static Uint8List? decodeKey(String? value) {
    if (value == null || value.isEmpty) return null;
    try {
      final bytes = base64Decode(value);
      return bytes.length == keyBytes ? bytes : null;
    } on FormatException {
      return null;
    }
  }

  static Uint8List? decodeNonce(Object? value) {
    if (value is! String || value.isEmpty) return null;
    try {
      final bytes = base64Decode(value);
      return bytes.length == nonceBytes ? bytes : null;
    } on FormatException {
      return null;
    }
  }

  /// HMAC over everything the two sides agreed on, so a proof cannot be
  /// replayed on another connection, device pair or direction.
  static Uint8List proof(
    Uint8List key, {
    required String label,
    required Uint8List clientNonce,
    required Uint8List serverNonce,
    required String senderDeviceId,
    required String targetDeviceId,
  }) {
    final message = BytesBuilder(copy: false)
      ..add(utf8.encode(label))
      ..addByte(0)
      ..add(clientNonce)
      ..add(serverNonce)
      ..add(utf8.encode(senderDeviceId))
      ..addByte(0)
      ..add(utf8.encode(targetDeviceId));
    final mac = legacy_crypto.Hmac(legacy_crypto.sha256, key)
        .convert(message.takeBytes());
    return Uint8List.fromList(mac.bytes);
  }

  static bool proofMatches(Uint8List expected, Object? presented) {
    if (presented is! String || presented.isEmpty) return false;
    final List<int> bytes;
    try {
      bytes = base64Decode(presented);
    } on FormatException {
      return false;
    }
    return constantTimeEquals(expected, bytes);
  }

  static bool constantTimeEquals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  /// The sender-to-receiver and receiver-to-sender stream keys.
  static Future<({Uint8List toReceiver, Uint8List toSender})> streamKeys(
    Uint8List key, {
    required Uint8List clientNonce,
    required Uint8List serverNonce,
  }) async {
    final salt = Uint8List.fromList([...clientNonce, ...serverNonce]);
    Future<Uint8List> derive(String info) async {
      final derived = await Hkdf(hmac: Hmac.sha256(), outputLength: 32)
          .deriveKey(
              secretKey: SecretKey(key), nonce: salt, info: utf8.encode(info));
      return Uint8List.fromList(await derived.extractBytes());
    }

    return (
      toReceiver: await derive('zap-lan-direct-stream-v1|to-receiver'),
      toSender: await derive('zap-lan-direct-stream-v1|to-sender'),
    );
  }

  /// A short, stable tag for an account, published over mDNS in place of the
  /// account id so the id itself is not broadcast to the network.
  static String ownerTag(String uid) {
    final digest =
        legacy_crypto.sha256.convert(utf8.encode('zap-lan-owner-v1|$uid'));
    return digest.toString().substring(0, 32);
  }

  static WebRTCChunkCipher newCipher(Uint8List keyBytes) {
    final processors = Platform.numberOfProcessors - 1;
    return createWebRTCChunkCipher(
      keyBytes: keyBytes,
      workerCount: processors < 1 ? 1 : (processors > 2 ? 2 : processors),
      allowNative: nativeCryptoAllowed(),
    );
  }
}
