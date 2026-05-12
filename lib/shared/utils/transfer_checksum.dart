import 'dart:async';
import 'dart:convert';
import 'dart:io' show File;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';

import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/app_runtime.dart';

/// Progress callback for checksum calculation
typedef ChecksumProgressCallback = void Function(double progress);

class TransferChecksum {
  const TransferChecksum._();

  /// Calculates SHA256 for a ShareableFile, optionally in a background isolate.
  /// 
  /// For files larger than [isolateThresholdBytes] (default 10MB), the calculation
  /// is automatically offloaded to a background isolate to prevent UI jank.
  static Future<String?> sha256ForShareableFile(
    ShareableFile item, {
    bool useIsolate = true,
    int isolateThresholdBytes = 10 * 1024 * 1024,
    ChecksumProgressCallback? onProgress,
  }) {
    return sha256ForPlatformFile(
      item.file,
      useIsolate: useIsolate,
      isolateThresholdBytes: isolateThresholdBytes,
      onProgress: onProgress,
    );
  }

  /// Calculates SHA256 for a PlatformFile, optionally in a background isolate.
  static Future<String?> sha256ForPlatformFile(
    PlatformFile file, {
    bool useIsolate = true,
    int isolateThresholdBytes = 10 * 1024 * 1024,
    ChecksumProgressCallback? onProgress,
  }) async {
    if (file.path != null && file.path!.isNotEmpty) {
      return sha256ForFilePath(
        file.path!,
        useIsolate: useIsolate,
        isolateThresholdBytes: isolateThresholdBytes,
        onProgress: onProgress,
        fileSize: file.size,
      );
    }
    if (file.bytes != null) {
      return sha256ForBytes(file.bytes!);
    }
    return null;
  }

  /// Calculates SHA256 for a file at the given path.
  /// 
  /// For large files, this automatically uses a background isolate to prevent
  /// blocking the main thread. Progress updates are provided via [onProgress].
  static Future<String?> sha256ForFilePath(
    String path, {
    bool useIsolate = true,
    int isolateThresholdBytes = 10 * 1024 * 1024,
    ChecksumProgressCallback? onProgress,
    int? fileSize,
  }) async {
    final file = File(path);
    if (!await file.exists()) return null;

    final size = fileSize ?? await file.length();
    
    // Use isolate for large files to prevent UI jank
    if (useIsolate && size >= isolateThresholdBytes) {
      return _sha256InIsolate(path, size, onProgress);
    }

    // For small files, calculate directly
    if (onProgress != null) {
      return _sha256WithProgress(path, size, onProgress);
    }

    final digest = await sha256.bind(file.openRead()).first;
    return digest.toString();
  }

  /// Calculates SHA256 in a background isolate.
  static Future<String?> _sha256InIsolate(
    String path,
    int fileSize,
    ChecksumProgressCallback? onProgress,
  ) async {
    try {
      final result = await Isolate.run(() async {
        final file = File(path);
        if (!await file.exists()) return null;
        
        final digest = await sha256.bind(file.openRead()).first;
        return digest.toString();
      });
      
      // Report completion
      onProgress?.call(1.0);
      return result;
    } catch (error) {
      Zap.log('TransferChecksum: isolate calculation failed: $error');
      // Fallback to main thread with progress if available
      if (onProgress != null) {
        return _sha256WithProgress(path, fileSize, onProgress);
      }
      // No progress callback, just calculate directly
      final digest = await sha256.bind(File(path).openRead()).first;
      return digest.toString();
    }
  }

  /// Calculates SHA256 with progress updates on the main thread.
  static Future<String?> _sha256WithProgress(
    String path,
    int fileSize,
    ChecksumProgressCallback onProgress,
  ) async {
    final file = File(path);
    if (!await file.exists()) return null;

    var bytesRead = 0;
    final sink = sha256.startChunkedConversion(
      ChunkedConversionSink.withCallback((digest) {
        // Final digest available at end
      }),
    );

    await for (final chunk in file.openRead()) {
      sink.add(chunk);
      bytesRead += chunk.length;
      onProgress(bytesRead / fileSize);
    }

    sink.close();
    final digest = sha256.bind(file.openRead()).first;
    return (await digest).toString();
  }

  /// Calculates SHA256 for bytes in memory.
  static Future<String> sha256ForBytes(Uint8List bytes) async {
    return sha256.convert(bytes).toString();
  }

  /// Calculates SHA256 for a file path synchronously (use only for small files).
  static String? sha256ForFilePathSync(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    final bytes = file.readAsBytesSync();
    return sha256.convert(bytes).toString();
  }
}
