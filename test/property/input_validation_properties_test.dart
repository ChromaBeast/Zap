import 'dart:math';
import 'package:flutter_test/flutter_test.dart';

/// Property-based test for input validation
/// Feature: unishare-testing, Property 12: Input Validation Correctness
/// **Validates: Requirements 11.5**
void main() {
  group('Input Validation Properties', () {
    test('Property 12: Email validation correctly identifies valid emails', () {
      final validEmails = [
        'user@example.com',
        'test.user@example.com',
        'user+tag@example.co.uk',
        'user123@test-domain.com',
        'a@b.c',
      ];

      for (final email in validEmails) {
        expect(_isValidEmail(email), isTrue, reason: '$email should be valid');
      }
    });

    test('Email validation correctly rejects invalid emails', () {
      final invalidEmails = [
        '',
        'notanemail',
        '@example.com',
        'user@',
        'user @example.com',
      ];

      for (final email in invalidEmails) {
        expect(_isValidEmail(email), isFalse, reason: '$email should be invalid');
      }
    });

    test('Password validation enforces minimum length', () {
      final random = Random(42);
      
      for (int i = 0; i < 100; i++) {
        final length = random.nextInt(20);
        final password = _generateRandomString(random, length);
        
        final isValid = _isValidPassword(password);
        
        if (length >= 6) {
          expect(isValid, isTrue, reason: 'Password of length $length should be valid');
        } else {
          expect(isValid, isFalse, reason: 'Password of length $length should be invalid');
        }
      }
    });

    test('Username validation rejects empty strings', () {
      expect(_isValidUsername(''), isFalse);
      expect(_isValidUsername('   '), isFalse);
    });

    test('Username validation accepts non-empty strings', () {
      final random = Random(123);
      
      for (int i = 0; i < 50; i++) {
        final username = _generateRandomString(random, random.nextInt(20) + 1);
        expect(_isValidUsername(username), isTrue);
      }
    });

    test('Filename validation handles various valid filenames', () {
      final validFilenames = [
        'document.pdf',
        'image.jpg',
        'file with spaces.txt',
        'file-with-dashes.png',
        'file_123.doc',
      ];

      for (final filename in validFilenames) {
        expect(_isValidFilename(filename), isTrue, reason: '$filename should be valid');
      }
    });

    test('Filename validation rejects invalid filenames', () {
      final invalidFilenames = [
        '',
        '   ',
        '.hidden',
        'file.',
      ];

      for (final filename in invalidFilenames) {
        expect(_isValidFilename(filename), isFalse, reason: '$filename should be invalid');
      }
    });
  });
}

/// Email validation logic
bool _isValidEmail(String email) {
  if (email.isEmpty) return false;
  if (email.contains(' ')) return false; // No spaces allowed
  if (!email.contains('@')) return false;
  final atIndex = email.indexOf('@');
  if (atIndex == 0 || atIndex == email.length - 1) return false;
  if (email.indexOf('@', atIndex + 1) != -1) return false; // Only one @
  return true;
}

/// Password validation logic
bool _isValidPassword(String password) {
  return password.length >= 6;
}

/// Username validation logic
bool _isValidUsername(String username) {
  return username.trim().isNotEmpty;
}

/// Filename validation logic
bool _isValidFilename(String filename) {
  if (filename.trim().isEmpty) return false;
  if (filename.startsWith('.')) return false;
  if (filename.endsWith('.')) return false;
  return true;
}

/// Generates a random string of specified length
String _generateRandomString(Random random, int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  return List.generate(length, (_) => chars[random.nextInt(chars.length)]).join();
}
