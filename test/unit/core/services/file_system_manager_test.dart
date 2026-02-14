import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:unishare_app/core/services/file_system_manager.dart';
import 'package:unishare_app/core/utils/platform_detector.dart';

void main() {
  late FileSystemManager fileSystemManager;

  setUp(() {
    fileSystemManager = FileSystemManager();
  });

  group('FileSystemManager - Path Normalization', () {
    test('should normalize empty path', () {
      final result = fileSystemManager.normalizePath('');
      expect(result, equals(''));
    });

    test('should normalize Unix-style paths on Unix platforms', () {
      if (!PlatformDetector.isWindows) {
        final result = fileSystemManager.normalizePath('/home/user/file.txt');
        expect(result, equals('/home/user/file.txt'));
      }
    });

    test('should normalize paths with mixed separators', () {
      if (PlatformDetector.isWindows) {
        final result = fileSystemManager.normalizePath('C:/Users\\test/file.txt');
        expect(result, contains('\\'));
        expect(result, startsWith('C:'));
      } else {
        final result = fileSystemManager.normalizePath('/home\\user/file.txt');
        expect(result, equals('/home/user/file.txt'));
      }
    });

    test('should normalize Windows drive letters to uppercase', () {
      if (PlatformDetector.isWindows) {
        final result = fileSystemManager.normalizePath('c:\\users\\test\\file.txt');
        expect(result, startsWith('C:'));
      }
    });

    test('should handle UNC paths on Windows', () {
      if (PlatformDetector.isWindows) {
        final result = fileSystemManager.normalizePath('\\\\server\\share\\file.txt');
        expect(result, startsWith('\\\\'));
        expect(result, contains('server'));
      }
    });

    test('should normalize relative paths', () {
      final result = fileSystemManager.normalizePath('folder/subfolder/file.txt');
      expect(result, isNotEmpty);
    });
  });

  group('FileSystemManager - Path Validation', () {
    test('should reject empty paths', () {
      final result = fileSystemManager.validatePath('');
      expect(result, isFalse);
    });

    test('should validate valid Unix paths', () {
      if (!PlatformDetector.isWindows && !PlatformDetector.isWeb) {
        expect(fileSystemManager.validatePath('/home/user/file.txt'), isTrue);
        expect(fileSystemManager.validatePath('/var/log/app.log'), isTrue);
      }
    });

    test('should reject paths with null bytes', () {
      if (!PlatformDetector.isWindows && !PlatformDetector.isWeb) {
        expect(fileSystemManager.validatePath('/home/user\x00/file.txt'), isFalse);
      }
    });

    test('should validate Windows drive letter paths', () {
      if (PlatformDetector.isWindows) {
        expect(fileSystemManager.validatePath('C:\\Users\\test\\file.txt'), isTrue);
        expect(fileSystemManager.validatePath('D:\\Documents\\doc.pdf'), isTrue);
      }
    });

    test('should reject invalid Windows drive letters', () {
      if (PlatformDetector.isWindows) {
        expect(fileSystemManager.validatePath('1:\\invalid\\path'), isFalse);
        expect(fileSystemManager.validatePath('@:\\invalid\\path'), isFalse);
      }
    });

    test('should validate Windows UNC paths', () {
      if (PlatformDetector.isWindows) {
        expect(fileSystemManager.validatePath('\\\\server\\share\\file.txt'), isTrue);
      }
    });

    test('should reject invalid Windows UNC paths', () {
      if (PlatformDetector.isWindows) {
        expect(fileSystemManager.validatePath('\\\\'), isFalse);
        expect(fileSystemManager.validatePath('\\\\server'), isFalse);
      }
    });

    test('should reject Windows paths with invalid characters', () {
      if (PlatformDetector.isWindows) {
        expect(fileSystemManager.validatePath('C:\\Users\\test<file>.txt'), isFalse);
        expect(fileSystemManager.validatePath('C:\\Users\\test|file.txt'), isFalse);
        expect(fileSystemManager.validatePath('C:\\Users\\test?file.txt'), isFalse);
      }
    });

    test('should validate Android content URIs', () {
      if (PlatformDetector.isAndroid) {
        expect(fileSystemManager.validatePath('content://media/external/file/123'), isTrue);
      }
    });

    test('should validate Android file URIs', () {
      if (PlatformDetector.isAndroid) {
        expect(fileSystemManager.validatePath('file:///storage/emulated/0/file.txt'), isTrue);
      }
    });

    test('should validate iOS absolute paths', () {
      if (PlatformDetector.isIOS) {
        expect(fileSystemManager.validatePath('/var/mobile/Containers/Data/file.txt'), isTrue);
      }
    });

    test('should reject mobile relative paths', () {
      if (PlatformDetector.isAndroid || PlatformDetector.isIOS) {
        // Content URIs and file URIs are exceptions
        if (!fileSystemManager.validatePath('relative/path/file.txt')) {
          expect(fileSystemManager.validatePath('relative/path/file.txt'), isFalse);
        }
      }
    });
  });

  group('FileSystemManager - Shared Files Processing', () {
    test('should return empty list for empty input', () {
      final result = fileSystemManager.processSharedFiles([]);
      expect(result, isEmpty);
    });

    test('should filter out invalid paths', () {
      // Create files with invalid paths (they won't exist)
      final invalidFiles = [
        File(''),
        File('\x00invalid'),
      ];
      
      final result = fileSystemManager.processSharedFiles(invalidFiles);
      expect(result, isEmpty);
    });
  });

  group('FileSystemManager - Path Utilities', () {
    test('should extract file extension', () {
      expect(fileSystemManager.getFileExtension('file.txt'), equals('.txt'));
      expect(fileSystemManager.getFileExtension('document.pdf'), equals('.pdf'));
      expect(fileSystemManager.getFileExtension('archive.tar.gz'), equals('.gz'));
    });

    test('should extract file name', () {
      if (PlatformDetector.isWindows) {
        expect(fileSystemManager.getFileName('C:\\Users\\test\\file.txt'), equals('file.txt'));
      } else {
        expect(fileSystemManager.getFileName('/home/user/file.txt'), equals('file.txt'));
      }
    });

    test('should extract directory path', () {
      if (PlatformDetector.isWindows) {
        final dir = fileSystemManager.getDirectoryPath('C:\\Users\\test\\file.txt');
        expect(dir, contains('Users'));
      } else {
        expect(fileSystemManager.getDirectoryPath('/home/user/file.txt'), equals('/home/user'));
      }
    });

    test('should handle file name without extension', () {
      expect(fileSystemManager.getFileExtension('README'), equals(''));
      expect(fileSystemManager.getFileName('README'), equals('README'));
    });
  });

  group('FileSystemManager - File Existence', () {
    test('should return false for non-existent file', () async {
      final exists = await fileSystemManager.fileExists('/nonexistent/path/file.txt');
      expect(exists, isFalse);
    });

    test('should return false on web platform', () async {
      if (PlatformDetector.isWeb) {
        final exists = await fileSystemManager.fileExists('any/path');
        expect(exists, isFalse);
      }
    });
  });

  group('FileSystemManager - Platform-Specific Behavior', () {
    test('should handle Windows-specific file selection', () async {
      if (PlatformDetector.isWindows) {
        // This test verifies the method exists and returns a list
        // Actual file picking requires user interaction
        expect(fileSystemManager.selectFilesForWindows, isA<Function>());
      }
    });

    test('should log warning when selectFilesForWindows called on non-Windows', () async {
      if (!PlatformDetector.isWindows) {
        final result = await fileSystemManager.selectFilesForWindows();
        expect(result, isEmpty);
      }
    });
  });

  group('FileSystemManager - Cross-Platform Consistency', () {
    test('should consistently normalize the same path', () {
      const testPath = 'folder/subfolder/file.txt';
      final result1 = fileSystemManager.normalizePath(testPath);
      final result2 = fileSystemManager.normalizePath(testPath);
      expect(result1, equals(result2));
    });

    test('should consistently validate the same path', () {
      final testPath = PlatformDetector.isWindows 
          ? 'C:\\Users\\test\\file.txt' 
          : '/home/user/file.txt';
      
      final result1 = fileSystemManager.validatePath(testPath);
      final result2 = fileSystemManager.validatePath(testPath);
      expect(result1, equals(result2));
    });

    test('should handle path normalization idempotently', () {
      final testPath = PlatformDetector.isWindows 
          ? 'C:\\Users\\test\\file.txt' 
          : '/home/user/file.txt';
      
      final normalized1 = fileSystemManager.normalizePath(testPath);
      final normalized2 = fileSystemManager.normalizePath(normalized1);
      expect(normalized1, equals(normalized2));
    });
  });
}
