import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

/// Standalone implementation of verification code generation
/// to verify the critical pairing logic without depending on
/// the full OfflineNearbyService.
///
/// This mirrors the _verificationCode logic from
/// offline_nearby_security_crypto.dart:
///   1. HMAC-SHA256(authKey, "verify:$requestId")
///   2. Take first 4 bytes as 32-bit integer
///   3. Modulo 1,000,000
///   4. Zero-pad to 6 digits
String generateVerificationCode(List<int> authKey, String requestId) {
  final digest = Hmac(sha256, authKey).convert(utf8.encode('verify:$requestId'));
  final value = ((digest.bytes[0] << 24) |
          (digest.bytes[1] << 16) |
          (digest.bytes[2] << 8) |
          digest.bytes[3]) %
      1000000;
  return value.toString().padLeft(6, '0');
}

void main() {
  group('VerificationCode', () {
    test('produces deterministic 6-digit code for same inputs', () {
      final authKey = List<int>.generate(32, (i) => i * 7);
      const requestId = 'test-request-123';

      final code1 = generateVerificationCode(authKey, requestId);
      final code2 = generateVerificationCode(authKey, requestId);

      expect(code1, code2);
      expect(code1.length, 6);
      expect(RegExp(r'^\d{6}$').hasMatch(code1), isTrue);
    });

    test('produces different codes for different request IDs', () {
      final authKey = List<int>.generate(32, (i) => i * 7);

      final code1 = generateVerificationCode(authKey, 'request-1');
      final code2 = generateVerificationCode(authKey, 'request-2');

      expect(code1, isNot(code2));
    });

    test('produces different codes for different auth keys', () {
      final authKey1 = List<int>.generate(32, (i) => i);
      final authKey2 = List<int>.generate(32, (i) => i + 1);

      final code1 = generateVerificationCode(authKey1, 'same-request');
      final code2 = generateVerificationCode(authKey2, 'same-request');

      expect(code1, isNot(code2));
    });

    test('code is always exactly 6 digits including leading zeros', () {
      // Test multiple inputs to ensure we hit edge cases
      for (var i = 0; i < 10; i++) {
        final authKey = List<int>.filled(32, i);
        final code = generateVerificationCode(authKey, 'request-$i');
        expect(code.length, 6);
        expect(RegExp(r'^\d{6}$').hasMatch(code), isTrue);
        // Parse to verify it's a valid number in range
        final numeric = int.parse(code);
        expect(numeric, lessThan(1000000));
        expect(numeric, greaterThanOrEqualTo(0));
      }
    });
  });
}
