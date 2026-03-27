import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';
import 'package:path/path.dart' as path;
import 'package:unishare_app/shared/utils/platform_detector.dart';

part 'file_system_manager_validator.dart';
part 'file_system_manager_picker.dart';
part 'file_system_manager_path.dart';

/// Manages file system operations with platform-specific handling
/// for file picking, path normalization, and validation.
class FileSystemManager extends GetxService {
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
        Get.log(
            'FileSystemManager: Shared file does not exist: $normalizedPath');
        continue;
      }

      validFiles.add(normalizedFile);
    }

    Get.log(
        'FileSystemManager: Processed ${validFiles.length} valid shared files');
    return validFiles;
  }
}
