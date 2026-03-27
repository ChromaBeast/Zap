part of 'file_system_manager.dart';

extension FileSystemValidator on FileSystemManager {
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
}
