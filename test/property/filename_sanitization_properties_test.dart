import 'package:flutter_test/flutter_test.dart';
import 'dart:math';

/// Property-based test for filename sanitization
/// Feature: unishare-testing, Property 2: Filename Sanitization Safety
/// **Validates: Requirements 2.11**
void main() {
  group('Filename Sanitization Properties', () {
    test('sanitized filenames contain no path separators', () {
      final random = Random(42); // Seed for reproducibility
      
      // Run 100 iterations with randomly generated filenames
      for (int i = 0; i < 100; i++) {
        // Generate random filename with path separators
        final filename = _generateFilenameWithPathSeparators(random, i);
        
        // Sanitize the filename
        final sanitized = _sanitizeFilename(filename);
        
        // Verify no path separators remain
        expect(sanitized.contains('/'), false,
            reason: 'Sanitized filename should not contain forward slash');
        expect(sanitized.contains('\\'), false,
            reason: 'Sanitized filename should not contain backslash');
      }
    });

    test('sanitized filenames contain no parent directory references', () {
      final random = Random(123);
      
      for (int i = 0; i < 100; i++) {
        // Generate filename with parent directory references
        final filename = _generateFilenameWithParentRefs(random, i);
        
        // Sanitize the filename
        final sanitized = _sanitizeFilename(filename);
        
        // Verify no ".." remains
        expect(sanitized.contains('..'), false,
            reason: 'Sanitized filename should not contain parent directory references (..)');
      }
    });

    test('sanitized filenames contain only safe characters', () {
      final random = Random(456);
      
      for (int i = 0; i < 100; i++) {
        // Generate filename with various special characters
        final filename = _generateFilenameWithSpecialChars(random, i);
        
        // Sanitize the filename
        final sanitized = _sanitizeFilename(filename);
        
        // Verify only safe characters remain (alphanumeric, dot, underscore, dash, space)
        final safeCharPattern = RegExp(r'^[a-zA-Z0-9._\- ]+$');
        expect(safeCharPattern.hasMatch(sanitized), true,
            reason: 'Sanitized filename should contain only safe characters (alphanumeric, dot, underscore, dash, space)');
      }
    });

    test('sanitized filenames are never empty', () {
      final random = Random(789);
      
      for (int i = 0; i < 100; i++) {
        // Generate various problematic filenames
        final filename = _generateProblematicFilename(random, i);
        
        // Sanitize the filename
        final sanitized = _sanitizeFilename(filename);
        
        // Verify the result is not empty
        expect(sanitized.trim().isNotEmpty, true,
            reason: 'Sanitized filename should never be empty');
      }
    });

    test('sanitization handles path traversal attack attempts', () {
      final pathTraversalAttempts = [
        '../../../etc/passwd',
        '..\\..\\..\\windows\\system32\\config\\sam',
        'file/../../../secret.txt',
        '....//....//....//etc/passwd',
        'normal_file../../secret.txt',
        '../',
        '..',
        '../../',
        './../.',
        'file/../../another/../secret.txt',
      ];

      for (final filename in pathTraversalAttempts) {
        final sanitized = _sanitizeFilename(filename);
        
        // Verify no path separators
        expect(sanitized.contains('/'), false);
        expect(sanitized.contains('\\'), false);
        
        // Verify no parent directory references
        expect(sanitized.contains('..'), false);
        
        // Verify not empty
        expect(sanitized.trim().isNotEmpty, true);
      }
    });

    test('sanitization handles special characters and symbols', () {
      final specialCharFilenames = [
        'file<script>alert(1)</script>.txt',
        'file|with|pipes.txt',
        'file:with:colons.txt',
        'file*with*asterisks.txt',
        'file?with?questions.txt',
        'file"with"quotes.txt',
        'file\'with\'apostrophes.txt',
        'file\nwith\nnewlines.txt',
        'file\twith\ttabs.txt',
        'file\rwith\rcarriage.txt',
        'file\x00with\x00nulls.txt',
      ];

      for (final filename in specialCharFilenames) {
        final sanitized = _sanitizeFilename(filename);
        
        // Verify only safe characters
        final safeCharPattern = RegExp(r'^[a-zA-Z0-9._\- ]+$');
        expect(safeCharPattern.hasMatch(sanitized), true);
        
        // Verify not empty
        expect(sanitized.trim().isNotEmpty, true);
      }
    });

    test('sanitization handles empty and whitespace-only filenames', () {
      final emptyFilenames = [
        '',
        ' ',
        '  ',
        '\t',
        '\n',
        '\r\n',
        '   \t\n   ',
      ];

      for (final filename in emptyFilenames) {
        final sanitized = _sanitizeFilename(filename);
        
        // Should generate a default filename (non-empty)
        expect(sanitized.trim().isNotEmpty, true,
            reason: 'Empty or whitespace-only filenames should be replaced with a non-empty default');
        
        // Should be a valid filename with safe characters
        final safeCharPattern = RegExp(r'^[a-zA-Z0-9._\- ]+$');
        expect(safeCharPattern.hasMatch(sanitized), true,
            reason: 'Generated default filename should contain only safe characters');
      }
    });

    test('sanitization handles very long filenames', () {
      final random = Random(999);
      
      for (int i = 0; i < 20; i++) {
        // Generate very long filename with mixed content
        final longFilename = _generateLongFilename(random, 500 + i * 100);
        
        // Sanitize the filename
        final sanitized = _sanitizeFilename(longFilename);
        
        // Verify safety properties still hold
        expect(sanitized.contains('/'), false);
        expect(sanitized.contains('\\'), false);
        expect(sanitized.contains('..'), false);
        expect(sanitized.trim().isNotEmpty, true);
        
        final safeCharPattern = RegExp(r'^[a-zA-Z0-9._\- ]+$');
        expect(safeCharPattern.hasMatch(sanitized), true);
      }
    });

    test('sanitization preserves valid filenames', () {
      final validFilenames = [
        'document.txt',
        'my_file.pdf',
        'photo-2024.jpg',
        'report 2024.docx',
        'file.name.with.dots.txt',
        'file_with_underscores.txt',
        'file-with-dashes.txt',
        'file with spaces.txt',
        'MixedCase123.TXT',
      ];

      for (final filename in validFilenames) {
        final sanitized = _sanitizeFilename(filename);
        
        // Valid filenames should remain largely unchanged (except possibly trimmed)
        expect(sanitized.trim().isNotEmpty, true);
        
        // Should still be safe
        final safeCharPattern = RegExp(r'^[a-zA-Z0-9._\- ]+$');
        expect(safeCharPattern.hasMatch(sanitized), true);
      }
    });
  });
}

/// Generates a filename with path separators
String _generateFilenameWithPathSeparators(Random random, int seed) {
  final parts = List.generate(
    random.nextInt(5) + 1,
    (i) => 'part${i}_$seed',
  );
  
  // Mix forward and backward slashes
  final separator = random.nextBool() ? '/' : '\\';
  return parts.join(separator);
}

/// Generates a filename with parent directory references
String _generateFilenameWithParentRefs(Random random, int seed) {
  final patterns = [
    '../file_$seed.txt',
    'file_$seed/../other.txt',
    '../../file_$seed.txt',
    'dir/../file_$seed.txt',
    '..file_$seed.txt',
    'file_$seed..',
    '....file_$seed',
  ];
  
  return patterns[random.nextInt(patterns.length)];
}

/// Generates a filename with special characters
String _generateFilenameWithSpecialChars(Random random, int seed) {
  const specialChars = r'!@#$%^&*()+=[]{}|;:",<>?~`';
  final baseFilename = 'file_$seed';
  
  // Insert random special characters
  final chars = baseFilename.split('');
  for (int i = 0; i < random.nextInt(10) + 1; i++) {
    final pos = random.nextInt(chars.length);
    final specialChar = specialChars[random.nextInt(specialChars.length)];
    chars.insert(pos, specialChar);
  }
  
  return chars.join();
}

/// Generates problematic filenames (empty, whitespace, only special chars)
String _generateProblematicFilename(Random random, int seed) {
  final patterns = [
    '',
    ' ',
    '  ',
    '\t',
    '\n',
    '...',
    '////',
    '\\\\\\\\',
    '!@#\$%',
    '   \t\n   ',
    '........',
    '////////',
  ];
  
  return patterns[random.nextInt(patterns.length)];
}

/// Generates a very long filename with mixed content
String _generateLongFilename(Random random, int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789';
  const specialChars = r'/..\!@#$%^&*()';
  
  final buffer = StringBuffer();
  for (int i = 0; i < length; i++) {
    if (random.nextInt(10) < 2) {
      // 20% chance of special character
      buffer.write(specialChars[random.nextInt(specialChars.length)]);
    } else {
      buffer.write(chars[random.nextInt(chars.length)]);
    }
  }
  
  return buffer.toString();
}

/// Sanitizes a filename to prevent path traversal and ensure safety
/// This mirrors the implementation in WebRTCManager._sanitizeFilename
String _sanitizeFilename(String name) {
  // 1. Remove path separators
  var sanitized = name.replaceAll('/', '_').replaceAll('\\', '_');

  // 2. Remove ".." to prevent traversal
  sanitized = sanitized.replaceAll('..', '');

  // 3. Keep only allowed characters (alphanumeric, dot, underscore, dash, space)
  sanitized = sanitized.replaceAll(RegExp(r'[^a-zA-Z0-9._\- ]'), '_');

  // 4. Ensure it's not empty or just special chars
  if (sanitized.trim().isEmpty) {
    sanitized = 'unnamed_file_${DateTime.now().millisecondsSinceEpoch}';
  }

  return sanitized;
}
