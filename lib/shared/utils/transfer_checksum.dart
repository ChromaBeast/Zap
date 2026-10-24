import 'dart:async';
import 'dart:io' show File;
import 'dart:isolate';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/state/zap.dart';
import 'transfer_checksum_cache.dart';

/// Progress callback for checksum calculation
typedef ChecksumProgressCallback = void Function(double progress);

class TransferChecksum {
  const TransferChecksum._();
  static final _cache = TransferChecksumCache();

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
    if (!kIsWeb && item.path != null && item.path!.isNotEmpty) {
      return sha256ForFilePath(
        item.path!,
        useIsolate: useIsolate,
        isolateThresholdBytes: isolateThresholdBytes,
        onProgress: onProgress,
        fileSize: item.size,
      );
    }
    if (item.file != null) {
      return _sha256ForStream(
        item.openRead(),
        fileSize: item.size,
        onProgress: onProgress,
      );
    }
    return Future.value(null);
  }

  /// Calculates SHA256 for a PlatformFile, optionally in a background isolate.
  static Future<String?> sha256ForPlatformFile(
    PlatformFile file, {
    bool useIsolate = true,
    int isolateThresholdBytes = 10 * 1024 * 1024,
    ChecksumProgressCallback? onProgress,
  }) async {
    return sha256ForShareableFile(
      await ShareableFile.fromPlatformFile(file),
      useIsolate: useIsolate,
      isolateThresholdBytes: isolateThresholdBytes,
      onProgress: onProgress,
    );
  }

  /// Computes SHA256 from a byte stream, optionally reporting progress.
  static Future<String?> _sha256ForStream(
    Stream<List<int>> stream, {
    int fileSize = 0,
    ChecksumProgressCallback? onProgress,
  }) async {
    final digestSink = _DigestSink();
    final inputSink = sha256.startChunkedConversion(digestSink);
    var bytesRead = 0;
    var lastYield = DateTime.now();
    try {
      await for (final chunk in stream) {
        inputSink.add(chunk);
        bytesRead += chunk.length;
        if (fileSize > 0 && onProgress != null) {
          onProgress((bytesRead / fileSize).clamp(0.0, 1.0));
        }
        if (kIsWeb &&
            DateTime.now().difference(lastYield).inMilliseconds >= 16) {
          await Future<void>.delayed(Duration.zero);
          lastYield = DateTime.now();
        }
      }
    } finally {
      inputSink.close();
    }
    onProgress?.call(1.0);
    return digestSink.value?.toString();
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
    final stat = await file.stat();
    final size = stat.size;
    final key =
        '${await file.resolveSymbolicLinks()}|$size|${stat.modified.microsecondsSinceEpoch}';
    Future<String?> calculate() async {
      final value = await _calculateFileHash(
        path,
        size,
        useIsolate: useIsolate,
        isolateThresholdBytes: isolateThresholdBytes,
        onProgress: onProgress,
      );
      final after = await file.stat();
      if (after.size != size || after.modified != stat.modified) {
        throw StateError('File changed during checksum calculation.');
      }
      return value;
    }

    final digest = await (onProgress == null
        ? _cache.getOrCompute(key, calculate)
        : calculate());
    onProgress?.call(1.0);
    return digest;
  }

  static Future<String?> _calculateFileHash(
    String path,
    int size, {
    required bool useIsolate,
    required int isolateThresholdBytes,
    ChecksumProgressCallback? onProgress,
  }) async {
    final file = File(path);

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

  /// Calculates SHA256 for a file path synchronously.
  /// Only safe for small files (< 1 MB). Throws in debug mode for larger files.
  static String? sha256ForFilePathSync(String path) {
    final file = File(path);
    if (!file.existsSync()) return null;
    assert(
      file.lengthSync() < 1024 * 1024,
      'sha256ForFilePathSync called on file > 1MB — use sha256ForFilePath instead',
    );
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
