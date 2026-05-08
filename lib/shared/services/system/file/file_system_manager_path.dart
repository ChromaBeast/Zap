part of 'file_system_manager.dart';

extension FileSystemPathUtils on FileSystemManager {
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
      AppResources.log('FileSystemManager: Error checking file existence: $e');
      return false;
    }
  }
}
