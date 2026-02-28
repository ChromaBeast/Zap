import 'dart:io';
import 'dart:typed_data';

/// Compression utilities for WebRTC file transfers.
class CompressionUtils {
  /// File extensions that benefit from compression.
  static const compressibleExtensions = {
    '.txt',
    '.json',
    '.xml',
    '.html',
    '.css',
    '.js',
    '.ts',
    '.dart',
    '.md',
    '.csv',
    '.log',
    '.yaml',
    '.yml',
    '.svg',
  };

  /// Returns true if the file likely benefits from compression.
  static bool shouldCompress(String fileName) {
    final ext = fileName.contains('.')
        ? '.${fileName.split('.').last.toLowerCase()}'
        : '';
    return compressibleExtensions.contains(ext);
  }

  /// Compresses data using gzip.
  static Uint8List compress(List<int> data) {
    return Uint8List.fromList(gzip.encode(data));
  }

  /// Decompresses gzip data.
  static Uint8List decompress(List<int> data) {
    return Uint8List.fromList(gzip.decode(data));
  }

  /// Returns compression ratio as percentage saved.
  static double compressionRatio(int original, int compressed) {
    if (original == 0) return 0;
    return (1 - (compressed / original)) * 100;
  }
}
