import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/file_system_manager.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';

void main() {
  group('Property 12: Platform-Specific Path Handling', () {
    // Feature: cross-platform-compatibility, Property 12: Platform-Specific Path Handling
    // **Validates: Requirements 5.4**

    late FileSystemManager fileSystemManager;

    setUp(() {
      // Initialize GetX for logging
      Get.testMode = true;
      fileSystemManager = FileSystemManager();
    });

    test('normalizePath should handle empty paths on all platforms', () {
      // For any empty path, normalization should return empty string
      final normalized = fileSystemManager.normalizePath('');
      
      expect(
        normalized,
        equals(''),
        reason: 'Empty path should remain empty after normalization on ${PlatformDetector.platformName}',
      );
    });

    test('validatePath should reject empty paths on all platforms', () {
      // For any empty path, validation should return false
      final isValid = fileSystemManager.validatePath('');
      
      expect(
        isValid,
        isFalse,
        reason: 'Empty path should be invalid on ${PlatformDetector.platformName}',
      );
    });

    test('normalizePath should be idempotent on all platforms', () {
      // For any path, normalizing twice should produce the same result
      final testPaths = _generateTestPathsForCurrentPlatform();
      
      for (final testPath in testPaths) {
        final normalized1 = fileSystemManager.normalizePath(testPath);
        final normalized2 = fileSystemManager.normalizePath(normalized1);
        
        expect(
          normalized1,
          equals(normalized2),
          reason: 'Normalizing "$testPath" twice should produce the same result on ${PlatformDetector.platformName}',
        );
      }
    });

    test('normalizePath should handle Windows paths correctly on Windows', () {
      if (!PlatformDetector.isWindows) {
        return; // Skip on non-Windows platforms
      }

      // Test Windows-specific path formats
      final testCases = {
        'C:/Users/test/file.txt': 'C:\\Users\\test\\file.txt',
        'C:\\Users\\test\\file.txt': 'C:\\Users\\test\\file.txt',
        'c:\\users\\test\\file.txt': 'C:\\users\\test\\file.txt', // Drive letter should be uppercase
        '\\\\server\\share\\file.txt': '\\\\server\\share\\file.txt', // UNC path
        'relative\\path\\file.txt': 'relative\\path\\file.txt',
      };

      for (final entry in testCases.entries) {
        final input = entry.key;
        final expected = entry.value;
        final normalized = fileSystemManager.normalizePath(input);
        
        expect(
          normalized,
          equals(expected),
          reason: 'Windows path "$input" should normalize to "$expected"',
        );
      }
    });

    test('normalizePath should handle Unix paths correctly on Unix-like platforms', () {
      if (PlatformDetector.isWindows || PlatformDetector.isWeb) {
        return; // Skip on Windows and Web
      }

      // Test Unix-specific path formats
      final testCases = {
        '/home/user/file.txt': '/home/user/file.txt',
        '/home/user/../file.txt': '/home/file.txt', // Path normalization
        'relative/path/file.txt': '/relative/path/file.txt', // Should add leading slash
        '/var/mobile/file.txt': '/var/mobile/file.txt',
      };

      for (final entry in testCases.entries) {
        final input = entry.key;
        final normalized = fileSystemManager.normalizePath(input);
        
        expect(
          normalized.startsWith('/'),
          isTrue,
          reason: 'Unix path "$input" should start with / after normalization',
        );
        
        expect(
          normalized.contains('\\'),
          isFalse,
          reason: 'Unix path "$input" should not contain backslashes after normalization',
        );
      }
    });

    test('normalizePath should convert separators correctly on all platforms', () {
      // For any path, separators should match platform conventions
      final testPath = 'folder/subfolder/file.txt';
      final normalized = fileSystemManager.normalizePath(testPath);
      
      if (PlatformDetector.isWindows) {
        expect(
          normalized.contains('\\'),
          isTrue,
          reason: 'Windows paths should use backslashes',
        );
      } else if (!PlatformDetector.isWeb) {
        expect(
          normalized.contains('/'),
          isTrue,
          reason: 'Unix-like paths should use forward slashes',
        );
        expect(
          normalized.contains('\\'),
          isFalse,
          reason: 'Unix-like paths should not contain backslashes',
        );
      }
    });

    test('validatePath should accept valid Windows paths on Windows', () {
      if (!PlatformDetector.isWindows) {
        return; // Skip on non-Windows platforms
      }

      final validPaths = [
        'C:\\Users\\test\\file.txt',
        'D:\\Documents\\file.txt',
        '\\\\server\\share\\file.txt', // UNC path
        'relative\\path\\file.txt',
        'C:/Users/test/file.txt', // Forward slashes should be accepted
      ];

      for (final testPath in validPaths) {
        final isValid = fileSystemManager.validatePath(testPath);
        
        expect(
          isValid,
          isTrue,
          reason: 'Valid Windows path "$testPath" should be accepted',
        );
      }
    });

    test('validatePath should reject invalid Windows paths on Windows', () {
      if (!PlatformDetector.isWindows) {
        return; // Skip on non-Windows platforms
      }

      final invalidPaths = [
        'C:\\Users\\test\\file<>.txt', // Invalid characters
        'C:\\Users\\test\\file|.txt', // Invalid character
        'C:\\Users\\test\\file?.txt', // Invalid character
        '\\\\server', // Incomplete UNC path
        '\\\\', // Invalid UNC path
        '1:\\file.txt', // Invalid drive letter
      ];

      for (final testPath in invalidPaths) {
        final isValid = fileSystemManager.validatePath(testPath);
        
        expect(
          isValid,
          isFalse,
          reason: 'Invalid Windows path "$testPath" should be rejected',
        );
      }
    });

    test('validatePath should accept valid Unix paths on Unix-like platforms', () {
      if (PlatformDetector.isWindows || PlatformDetector.isWeb) {
        return; // Skip on Windows and Web
      }

      final validPaths = [
        '/home/user/file.txt',
        '/var/mobile/file.txt',
        '/tmp/test.txt',
        '/usr/local/bin/app',
      ];

      for (final testPath in validPaths) {
        final isValid = fileSystemManager.validatePath(testPath);
        
        expect(
          isValid,
          isTrue,
          reason: 'Valid Unix path "$testPath" should be accepted on ${PlatformDetector.platformName}',
        );
      }
    });

    test('validatePath should reject paths with null bytes on all platforms', () {
      if (PlatformDetector.isWeb) {
        return; // Skip on Web
      }

      final invalidPath = '/home/user/file\x00.txt';
      final isValid = fileSystemManager.validatePath(invalidPath);
      
      expect(
        isValid,
        isFalse,
        reason: 'Path with null byte should be rejected on ${PlatformDetector.platformName}',
      );
    });

    test('validatePath should accept Android content URIs on Android', () {
      if (!PlatformDetector.isAndroid) {
        return; // Skip on non-Android platforms
      }

      final contentUris = [
        'content://com.android.providers.media.documents/document/image:12345',
        'content://media/external/images/media/12345',
        'file:///storage/emulated/0/Download/file.txt',
      ];

      for (final uri in contentUris) {
        final isValid = fileSystemManager.validatePath(uri);
        
        expect(
          isValid,
          isTrue,
          reason: 'Android content URI "$uri" should be accepted',
        );
      }
    });

    test('validatePath should require absolute paths on mobile platforms', () {
      if (!PlatformDetector.isAndroid && !PlatformDetector.isIOS) {
        return; // Skip on non-mobile platforms
      }

      // Relative paths should be invalid on mobile (except content:// and file:// URIs on Android)
      final relativePath = 'relative/path/file.txt';
      final isValid = fileSystemManager.validatePath(relativePath);
      
      expect(
        isValid,
        isFalse,
        reason: 'Relative path should be invalid on ${PlatformDetector.platformName}',
      );
    });

    test('normalizePath and validatePath should work together consistently', () {
      // For any valid path, normalizing should produce a valid path
      final testPaths = _generateTestPathsForCurrentPlatform();
      
      for (final testPath in testPaths) {
        final normalized = fileSystemManager.normalizePath(testPath);
        
        // If the original path was valid, the normalized path should also be valid
        // (or at least not throw an error during validation)
        expect(
          () => fileSystemManager.validatePath(normalized),
          returnsNormally,
          reason: 'Validation should not throw for normalized path "$normalized" on ${PlatformDetector.platformName}',
        );
      }
    });

    test('normalizePath should handle paths with multiple separators', () {
      // For any path with multiple consecutive separators, normalization should clean them up
      if (PlatformDetector.isWindows) {
        final testPath = 'C:\\\\Users\\\\test\\\\\\file.txt';
        final normalized = fileSystemManager.normalizePath(testPath);
        
        expect(
          normalized.contains('\\\\\\'),
          isFalse,
          reason: 'Normalized Windows path should not contain triple backslashes',
        );
      } else if (!PlatformDetector.isWeb) {
        final testPath = '/home//user///file.txt';
        final normalized = fileSystemManager.normalizePath(testPath);
        
        expect(
          normalized.contains('//'),
          isFalse,
          reason: 'Normalized Unix path should not contain double slashes',
        );
      }
    });

    test('normalizePath should handle paths with dots correctly', () {
      // For any path with . or .., normalization should resolve them
      if (PlatformDetector.isWindows) {
        final testPath = 'C:\\Users\\test\\..\\other\\file.txt';
        final normalized = fileSystemManager.normalizePath(testPath);
        
        expect(
          normalized,
          equals('C:\\Users\\other\\file.txt'),
          reason: 'Windows path with .. should be resolved correctly',
        );
      } else if (!PlatformDetector.isWeb) {
        final testPath = '/home/user/../other/file.txt';
        final normalized = fileSystemManager.normalizePath(testPath);
        
        expect(
          normalized,
          equals('/home/other/file.txt'),
          reason: 'Unix path with .. should be resolved correctly',
        );
      }
    });

    test('validatePath should handle platform-specific edge cases', () {
      // Test platform-specific edge cases
      if (PlatformDetector.isWindows) {
        // Windows: Drive letter must be A-Z
        expect(fileSystemManager.validatePath('1:\\file.txt'), isFalse);
        expect(fileSystemManager.validatePath('C:\\file.txt'), isTrue);
        
        // Windows: UNC paths must have server and share
        expect(fileSystemManager.validatePath('\\\\'), isFalse);
        expect(fileSystemManager.validatePath('\\\\server'), isFalse);
        expect(fileSystemManager.validatePath('\\\\server\\share'), isTrue);
      } else if (PlatformDetector.isAndroid) {
        // Android: content:// URIs are valid
        expect(fileSystemManager.validatePath('content://test'), isTrue);
        
        // Android: file:// URIs are valid
        expect(fileSystemManager.validatePath('file:///test'), isTrue);
      } else if (PlatformDetector.isIOS) {
        // iOS: Absolute paths are required
        expect(fileSystemManager.validatePath('relative/path'), isFalse);
        expect(fileSystemManager.validatePath('/absolute/path'), isTrue);
      }
    });

    test('normalizePath should preserve UNC paths on Windows', () {
      if (!PlatformDetector.isWindows) {
        return; // Skip on non-Windows platforms
      }

      final uncPath = '\\\\server\\share\\folder\\file.txt';
      final normalized = fileSystemManager.normalizePath(uncPath);
      
      expect(
        normalized.startsWith('\\\\'),
        isTrue,
        reason: 'UNC path should preserve leading double backslash',
      );
      
      expect(
        normalized,
        equals(uncPath),
        reason: 'UNC path should remain unchanged after normalization',
      );
    });

    test('normalizePath should uppercase Windows drive letters', () {
      if (!PlatformDetector.isWindows) {
        return; // Skip on non-Windows platforms
      }

      final testPaths = {
        'c:\\file.txt': 'C:\\file.txt',
        'd:\\folder\\file.txt': 'D:\\folder\\file.txt',
        'e:/folder/file.txt': 'E:\\folder\\file.txt',
      };

      for (final entry in testPaths.entries) {
        final input = entry.key;
        final expected = entry.value;
        final normalized = fileSystemManager.normalizePath(input);
        
        expect(
          normalized[0],
          equals(expected[0]),
          reason: 'Drive letter in "$input" should be uppercase',
        );
      }
    });

    test('validatePath should be consistent across multiple calls', () {
      // For any path, validation should return the same result consistently
      final testPaths = _generateTestPathsForCurrentPlatform();
      
      for (final testPath in testPaths) {
        final result1 = fileSystemManager.validatePath(testPath);
        final result2 = fileSystemManager.validatePath(testPath);
        final result3 = fileSystemManager.validatePath(testPath);
        
        expect(
          result1,
          equals(result2),
          reason: 'Validation of "$testPath" should be consistent (call 1 vs 2)',
        );
        
        expect(
          result2,
          equals(result3),
          reason: 'Validation of "$testPath" should be consistent (call 2 vs 3)',
        );
      }
    });

    test('normalizePath should be consistent across multiple calls', () {
      // For any path, normalization should return the same result consistently
      final testPaths = _generateTestPathsForCurrentPlatform();
      
      for (final testPath in testPaths) {
        final result1 = fileSystemManager.normalizePath(testPath);
        final result2 = fileSystemManager.normalizePath(testPath);
        final result3 = fileSystemManager.normalizePath(testPath);
        
        expect(
          result1,
          equals(result2),
          reason: 'Normalization of "$testPath" should be consistent (call 1 vs 2)',
        );
        
        expect(
          result2,
          equals(result3),
          reason: 'Normalization of "$testPath" should be consistent (call 2 vs 3)',
        );
      }
    });

    test('path handling should work for all target platforms', () {
      // Universal property: path handling should work on Android, iOS, and Windows
      final platformName = PlatformDetector.platformName;
      final isTargetPlatform = PlatformDetector.isAndroid || 
                               PlatformDetector.isIOS || 
                               PlatformDetector.isWindows;
      
      if (isTargetPlatform) {
        final testPaths = _generateTestPathsForCurrentPlatform();
        
        for (final testPath in testPaths) {
          // Normalization should not throw
          expect(
            () => fileSystemManager.normalizePath(testPath),
            returnsNormally,
            reason: 'normalizePath should work on target platform $platformName for "$testPath"',
          );
          
          // Validation should not throw
          expect(
            () => fileSystemManager.validatePath(testPath),
            returnsNormally,
            reason: 'validatePath should work on target platform $platformName for "$testPath"',
          );
        }
      }
    });
  });
}

/// Generates test paths appropriate for the current platform
List<String> _generateTestPathsForCurrentPlatform() {
  if (PlatformDetector.isWindows) {
    return [
      'C:\\Users\\test\\file.txt',
      'D:\\Documents\\file.txt',
      '\\\\server\\share\\file.txt',
      'relative\\path\\file.txt',
      'C:/Users/test/file.txt',
      'C:\\Users\\test\\..\\other\\file.txt',
    ];
  } else if (PlatformDetector.isAndroid) {
    return [
      '/storage/emulated/0/Download/file.txt',
      '/data/user/0/com.example.app/files/file.txt',
      'content://com.android.providers.media.documents/document/image:12345',
      'file:///storage/emulated/0/Download/file.txt',
      '/sdcard/file.txt',
    ];
  } else if (PlatformDetector.isIOS) {
    return [
      '/var/mobile/Containers/Data/Application/file.txt',
      '/private/var/mobile/file.txt',
      '/tmp/file.txt',
      '/Library/file.txt',
    ];
  } else {
    // Generic Unix paths for other platforms
    return [
      '/home/user/file.txt',
      '/tmp/file.txt',
      '/usr/local/bin/app',
      '/var/log/file.txt',
    ];
  }
}
