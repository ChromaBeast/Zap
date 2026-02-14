import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:unishare_app/core/utils/platform_detector.dart';

/// Manages file system operations with platform-specific handling
/// for file picking, path normalization, and validation.
class FileSystemManager extends GetxService {
  /// Picks files from the file system with platform-appropriate behavior
  ///
  /// [type] - The type of files to pick (default: any)
  /// [allowMultiple] - Whether to allow multiple file selection (default: false)
  ///
  /// Returns a list of selected files or empty list if cancelled
  Future<List<PlatformFile>> pickFiles({
    FileType type = FileType.any,
    bool allowMultiple = false,
  }) async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: type,
        allowMultiple: allowMultiple,
        withData: PlatformDetector.isWeb,
      );

      if (result == null || result.files.isEmpty) {
        Get.log('FileSystemManager: File picking cancelled');
        return [];
      }

      Get.log('FileSystemManager: Picked ${result.files.length} file(s)');
      return result.files;
    } catch (e) {
      Get.log('FileSystemManager: Error picking files: $e');
      return [];
    }
  }

  /// Normalizes a file path according to platform-specific conventions
  ///
  /// [filePath] - The path to normalize
  ///
  /// Returns the normalized path
  String normalizePath(String filePath) {
    if (filePath.isEmpty) {
      return filePath;
    }

    // Use path package for cross-platform normalization
    String normalized = path.normalize(filePath);

    // Platform-specific handling
    if (PlatformDetector.isWindows) {
      // Windows: Handle UNC paths and drive letters
      // Ensure backslashes are used consistently
      normalized = normalized.replaceAll('/', '\\');
      
      // Handle UNC paths (\\server\share)
      if (normalized.startsWith('\\\\')) {
        // UNC path - keep as is
        return normalized;
      }
      
      // Ensure drive letter is uppercase
      if (normalized.length >= 2 && normalized[1] == ':') {
        normalized = normalized[0].toUpperCase() + normalized.substring(1);
      }
    } else {
      // Unix-like systems (Android, iOS, Linux, macOS)
      // Ensure forward slashes are used
      normalized = normalized.replaceAll('\\', '/');
      
      // Ensure absolute paths start with /
      if (!normalized.startsWith('/') && !PlatformDetector.isWeb) {
        normalized = '/$normalized';
      }
    }

    return normalized;
  }

  /// Validates a file path for the current platform
  ///
  /// [filePath] - The path to validate
  ///
  /// Returns true if the path is valid for the current platform
  bool validatePath(String filePath) {
    if (filePath.isEmpty) {
      return false;
    }

    // Web platform has different path handling
    if (PlatformDetector.isWeb) {
      // Web paths are typically blob URLs or data URLs
      return filePath.isNotEmpty;
    }

    if (PlatformDetector.isWindows) {
      return _validateWindowsPath(filePath);
    } else if (PlatformDetector.isAndroid || PlatformDetector.isIOS) {
      return _validateMobilePath(filePath);
    } else {
      // Linux, macOS, and other Unix-like systems
      return _validateUnixPath(filePath);
    }
  }

  /// Validates a Windows file path
  bool _validateWindowsPath(String filePath) {
    // Windows paths cannot contain null bytes
    if (filePath.contains('\x00')) {
      return false;
    }
    
    // Check for invalid characters in Windows paths
    final invalidChars = RegExp(r'[<>:"|?*]');
    
    // UNC path validation (\\server\share\path)
    if (filePath.startsWith('\\\\')) {
      // Must have at least server and share name
      final parts = filePath.substring(2).split('\\');
      if (parts.length < 2 || parts[0].isEmpty || parts[1].isEmpty) {
        return false;
      }
      // Check for invalid characters in path components
      return !invalidChars.hasMatch(filePath.substring(2));
    }

    // Drive letter path validation (C:\path)
    if (filePath.length >= 3 && filePath[1] == ':') {
      final driveLetter = filePath[0].toUpperCase();
      if (driveLetter.codeUnitAt(0) < 'A'.codeUnitAt(0) ||
          driveLetter.codeUnitAt(0) > 'Z'.codeUnitAt(0)) {
        return false;
      }
      
      // Check separator after drive letter
      if (filePath[2] != '\\' && filePath[2] != '/') {
        return false;
      }
      
      // Check for invalid characters in the rest of the path
      return !invalidChars.hasMatch(filePath.substring(3));
    }

    // Relative path - check for invalid characters
    return !invalidChars.hasMatch(filePath);
  }

  /// Validates a Unix-like file path (Linux, macOS)
  bool _validateUnixPath(String filePath) {
    // Unix paths cannot contain null bytes
    if (filePath.contains('\x00')) {
      return false;
    }

    // Check for valid absolute or relative path
    // Unix paths are quite permissive, most characters are allowed
    // The main restriction is no null bytes
    return true;
  }

  /// Validates a mobile platform file path (Android, iOS)
  bool _validateMobilePath(String filePath) {
    // Mobile paths follow Unix conventions but with additional restrictions
    
    // Cannot contain null bytes
    if (filePath.contains('\x00')) {
      return false;
    }

    if (PlatformDetector.isAndroid) {
      // Android: Check for content:// URIs (scoped storage)
      if (filePath.startsWith('content://')) {
        // Content URIs are valid
        return true;
      }
      
      // Android: Check for file:// URIs
      if (filePath.startsWith('file://')) {
        return true;
      }
      
      // Regular file paths should be absolute
      if (!filePath.startsWith('/')) {
        return false;
      }
    } else if (PlatformDetector.isIOS) {
      // iOS: Paths should be within app sandbox
      // Typically start with /var/mobile/ or /private/var/
      // For validation purposes, just ensure it's an absolute path
      if (!filePath.startsWith('/')) {
        return false;
      }
    }

    return true;
  }

  /// Handles shared files from share_handler on Android
  ///
  /// This method processes files received through Android's share intent.
  /// It normalizes and validates the paths before returning them.
  ///
  /// [sharedFiles] - List of files received from share intent
  ///
  /// Returns a list of validated File objects
  List<File> processSharedFiles(List<File> sharedFiles) {
    if (sharedFiles.isEmpty) {
      Get.log('FileSystemManager: No shared files to process');
      return [];
    }

    final validFiles = <File>[];
    
    for (final file in sharedFiles) {
      final filePath = file.path;
      
      // Normalize the path
      final normalizedPath = normalizePath(filePath);
      
      // Validate the path
      if (!validatePath(normalizedPath)) {
        Get.log('FileSystemManager: Invalid shared file path: $filePath');
        continue;
      }

      // Check if file exists
      final normalizedFile = File(normalizedPath);
      if (!normalizedFile.existsSync()) {
        Get.log('FileSystemManager: Shared file does not exist: $normalizedPath');
        continue;
      }

      validFiles.add(normalizedFile);
    }

    Get.log('FileSystemManager: Processed ${validFiles.length} valid shared files');
    return validFiles;
  }

  /// Provides alternative file selection method for Windows
  ///
  /// On Windows, share_handler has limited support, so this method
  /// provides a standard file picker as an alternative.
  ///
  /// Returns a list of selected files
  Future<List<File>> selectFilesForWindows() async {
    if (!PlatformDetector.isWindows) {
      Get.log('FileSystemManager: selectFilesForWindows called on non-Windows platform');
      return [];
    }

    final platformFiles = await pickFiles(allowMultiple: true);
    
    if (platformFiles.isEmpty) {
      return [];
    }

    final files = <File>[];
    for (final platformFile in platformFiles) {
      if (platformFile.path != null) {
        final normalizedPath = normalizePath(platformFile.path!);
        if (validatePath(normalizedPath)) {
          files.add(File(normalizedPath));
        }
      }
    }

    Get.log('FileSystemManager: Selected ${files.length} files on Windows');
    return files;
  }

  /// Gets the file extension from a path
  String getFileExtension(String filePath) {
    return path.extension(filePath);
  }

  /// Gets the file name from a path
  String getFileName(String filePath) {
    return path.basename(filePath);
  }

  /// Gets the directory path from a file path
  String getDirectoryPath(String filePath) {
    return path.dirname(filePath);
  }

  /// Checks if a file exists at the given path
  Future<bool> fileExists(String filePath) async {
    if (PlatformDetector.isWeb) {
      // Web platform doesn't have traditional file system access
      return false;
    }

    try {
      final file = File(normalizePath(filePath));
      return await file.exists();
    } catch (e) {
      Get.log('FileSystemManager: Error checking file existence: $e');
      return false;
    }
  }
}
