import 'dart:async';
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
    final bytes = await file.readAsBytes();
    return sha256ForBytes(bytes);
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
      final result = await Isolate.run(() {
        final file = File(path);
        if (!file.existsSync()) return null;

        final digestSink = _DigestSink();
        final inputSink = sha256.startChunkedConversion(digestSink);
        final accessFile = file.openSync();

        try {
          final buffer = Uint8List(64 * 1024);
          while (true) {
            final bytesRead = accessFile.readIntoSync(buffer);
            if (bytesRead <= 0) break;
            if (bytesRead < buffer.length) {
              inputSink.add(buffer.sublist(0, bytesRead));
            } else {
              inputSink.add(buffer);
            }
          }
        } finally {
          inputSink.close();
          accessFile.closeSync();
        }

        return digestSink.value?.toString();
      });

      onProgress?.call(1.0);
      return result;
    } catch (error) {
      Zap.log('TransferChecksum: isolate calculation failed: $error');
      if (onProgress != null) {
        return _sha256WithProgress(path, fileSize, onProgress);
      }
      final file = File(path);
      if (!await file.exists()) return null;
      final digest = await sha256.bind(file.openRead()).first;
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

    final digestSink = _DigestSink();
    final inputSink = sha256.startChunkedConversion(digestSink);
    var bytesRead = 0;

    await for (final chunk in file.openRead()) {
      inputSink.add(chunk);
      bytesRead += chunk.length;
      if (fileSize > 0) {
        onProgress(bytesRead / fileSize);
      }
    }

    inputSink.close();
    return digestSink.value?.toString();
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

class _DigestSink implements Sink<Digest> {
  Digest? value;

  @override
  void add(Digest data) {
    value = data;
  }

  @override
  void close() {}
}

