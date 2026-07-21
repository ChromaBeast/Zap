part of '../webrtc_manager.dart';

class _WebRTCEncryptedPayload {
  const _WebRTCEncryptedPayload({
    required this.nonce,
    required this.cipherText,
    required this.mac,
  });

  final List<int> nonce;
  final List<int> cipherText;
  final List<int> mac;

  Map<String, dynamic> toMap() {
    return {
      'nonce': base64UrlEncode(nonce),
      'cipherText': base64UrlEncode(cipherText),
      'mac': base64UrlEncode(mac),
    };
  }
}

class _WebRTCChunkFrame {
  const _WebRTCChunkFrame({
    required this.plainSize,
    required this.payload,
  });

  final int plainSize;
  final _WebRTCEncryptedPayload payload;
}

_WebRTCEncryptedPayload _encryptedPayloadFromMap(Map<String, dynamic> data) {
  final nonce = data['nonce']?.toString();
  final cipherText = data['cipherText']?.toString();
  final mac = data['mac']?.toString();
  if (nonce == null || cipherText == null || mac == null) {
    throw const FormatException('Encrypted payload is missing fields.');
  }
  return _WebRTCEncryptedPayload(
    nonce: base64Url.decode(nonce),
    cipherText: base64Url.decode(cipherText),
    mac: base64Url.decode(mac),
  );
}
