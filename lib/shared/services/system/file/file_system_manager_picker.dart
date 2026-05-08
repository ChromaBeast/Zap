part of 'file_system_manager.dart';

extension FileSystemPicker on FileSystemManager {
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
      final result = await FilePicker.pickFiles(
        type: type,
        allowMultiple: allowMultiple,
        withData: PlatformDetector.isWeb,
      );

      if (result == null || result.files.isEmpty) {
        AppResources.log('FileSystemManager: File picking cancelled');
        return [];
      }

      AppResources.log('FileSystemManager: Picked ${result.files.length} file(s)');
      return result.files;
    } catch (e) {
      AppResources.log('FileSystemManager: Error picking files: $e');
      return [];
    }
  }

  /// Provides alternative file selection method for Windows
  ///
  /// On Windows, share_handler has limited support, so this method
  /// provides a standard file picker as an alternative.
  ///
  /// Returns a list of selected files
  Future<List<File>> selectFilesForWindows() async {
    if (!PlatformDetector.isWindows) {
      AppResources.log(
          'FileSystemManager: selectFilesForWindows called on non-Windows platform');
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

    AppResources.log('FileSystemManager: Selected ${files.length} files on Windows');
    return files;
  }
}
