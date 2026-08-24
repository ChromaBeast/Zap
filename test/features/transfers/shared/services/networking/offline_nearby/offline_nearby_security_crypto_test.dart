@Skip(
    'offline_nearby_security_crypto.dart exposes only library-private symbols: '
    'extension OfflineNearbySecurityCrypto on OfflineNearbyService with private '
    'methods (_createSecureSession, _verificationCode, _sessionToken, '
    '_confirmProof, _encryptJson/_decryptJson, _encryptChunk/_decryptChunk) and '
    'private types (_OfflineNearbySecureSession, _OfflineNearbyEncryptedPayload, '
    '_OfflineNearbySecurityException). The only call sites run inside '
    'HttpServer request handlers (offline_nearby_server.dart), and this repo '
    'forbids sockets/network in unit tests. Exercising this code directly '
    'requires a lib/ refactor that extracts a public crypto core; until then '
    'the pairing/verification-code protocol is guarded only by manual testing. '
    'Intent reference: docs/security_audit_nearby_transport.md.')
library;

import 'package:flutter_test/flutter_test.dart';

void main() {
  // Kept so the skip reason above stays visible in CI output until the
  // security crypto core gets a public seam.
  test('Offline nearby security crypto is intentionally untested', () {
    expect(OfflineNearbySecurityCryptoCoverage.docReason, isNotEmpty);
  });
}

/// Placeholder documenting the blocked coverage; see the library-level skip.
class OfflineNearbySecurityCryptoCoverage {
  static const docReason =
      'Library-private symbols only; entry points are socket-bound HTTP '
      'handlers, which unit tests must not open.';
}
