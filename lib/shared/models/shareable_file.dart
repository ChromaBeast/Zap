import 'dart:io' show Directory, File, FileSystemException;
import 'dart:typed_data';
import 'share_content_kind.dart';
export 'share_content_kind.dart';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart' as p;

class ShareableFile {
  ShareableFile({
    required this.name,
    required this.size,
    this.path,
    this.platformFile,
    String? relativePath,
    this.sourceRoot,
    this.contentKind = ShareContentKind.file,
  }) : relativePath = relativePath ?? name;

  final String name;
  final int size;
  final String? path;
  final PlatformFile? platformFile;
  final String relativePath;
  final String? sourceRoot;
  final ShareContentKind contentKind;

  PlatformFile? get file => platformFile;
  String get fileName => name;
  bool get cameFromDirectory => sourceRoot != null;

  /// Opens a fresh, bounded reader. Browser handles are never local paths.
  Stream<List<int>> openRead([int offset = 0]) {
    if (offset < 0 || offset > size) {
      throw RangeError.range(offset, 0, size, 'offset');
    }
    if (!kIsWeb && path != null && path!.isNotEmpty) {
      return File(path!).openRead(offset);
    }
    final source = platformFile;
    if (source == null) {
      throw StateError('The selected file has no readable source.');
    }
    return _readPlatformSource(source, offset);
  }

  Stream<List<int>> _readPlatformSource(
      PlatformFile source, int offset) async* {
    var remaining = offset;
    var read = 0;
    await for (final chunk in source.readAsByteStream()) {
      read += chunk.length;
      if (read > size) throw StateError('File exceeds its declared size.');
      if (remaining >= chunk.length) {
        remaining -= chunk.length;
        continue;
      }
      final start = remaining;
      remaining = 0;
      // Some in-memory handles emit the entire file as one chunk. Bound each
      // hash/send operation without copying the existing typed byte storage.
      for (var i = start; i < chunk.length; i += 64 * 1024) {
        final end = (i + 64 * 1024).clamp(0, chunk.length);
        yield Uint8List.sublistView(chunk, i, end);
      }
    }
    if (read != size) {
      throw StateError('File length differs from its metadata.');
    }
  }

  String get normalizedRelativePath {
    final parts =
        p.split(relativePath).where((part) => part.isNotEmpty).toList();
    return parts.isEmpty ? name : p.posix.joinAll(parts);
  }

  String get displayPath => cameFromDirectory ? normalizedRelativePath : name;

  ShareableFile copyWith({
    String? name,
    int? size,
    String? path,
    PlatformFile? platformFile,
    String? relativePath,
    String? sourceRoot,
    ShareContentKind? contentKind,
  }) {
    return ShareableFile(
      name: name ?? this.name,
      size: size ?? this.size,
      path: path ?? this.path,
      platformFile: platformFile ?? this.platformFile,
      relativePath: relativePath ?? this.relativePath,
      sourceRoot: sourceRoot ?? this.sourceRoot,
      contentKind: contentKind ?? this.contentKind,
    );
  }

  static Future<ShareableFile> fromPlatformFile(
    PlatformFile file, {
    String? relativePath,
    String? sourceRoot,
  }) async {
    // Read metadata first: a stream-only handle must not be consumed to measure
    // it, and PlatformFile.path may throw on browser implementations.
    final size = file.lengthSync() ?? await file.length();
    if (size == null || size < 0) {
      throw StateError('The selected file size is unavailable.');
    }
    return ShareableFile(
      name: file.name,
      size: size,
      path: kIsWeb ? null : file.path,
      platformFile: file,
      relativePath: relativePath,
      sourceRoot: sourceRoot,
    );
  }

  static Future<List<ShareableFile>> fromPlatformFiles(
    Iterable<PlatformFile> files,
  ) async {
    return Future.wait(files.map(fromPlatformFile));
  }

  /// Lists every regular file below [directoryPath] (links are not followed),
  /// sorted case-insensitively by relative path.
  ///
  /// With [onUnreadable], entries that cannot be listed or stat'ed are skipped
  /// and reported by their own path; without it the first error is rethrown.
  /// [onProgress] receives the number of files found so far, and a scan whose
  /// [isCancelled] returns true throws [DirectoryScanCancelledException].
  static Future<List<ShareableFile>> fromDirectory(
    String directoryPath, {
    void Function(String path)? onUnreadable,
    void Function(int filesFound)? onProgress,
    bool Function()? isCancelled,
    int statBatchSize = 64,
  }) async {
    void checkCancelled() {
      if (isCancelled?.call() ?? false) throw DirectoryScanCancelledException();
    }

    final root = Directory(directoryPath);
    if (!await root.exists()) {
      return const <ShareableFile>[];
    }
    final batchSize = statBatchSize < 1 ? 1 : statBatchSize;

    final fileEntities = <File>[];
    final entities = root.list(recursive: true, followLinks: false);
    await for (final entity in onUnreadable == null
        ? entities
        : entities.handleError((Object error) => onUnreadable(
            error is FileSystemException && error.path != null
                ? error.path!
                : directoryPath))) {
      checkCancelled();
      if (entity is File) {
        fileEntities.add(entity);
        if (fileEntities.length % batchSize == 0) {
          onProgress?.call(fileEntities.length);
        }
      }
    }
    onProgress?.call(fileEntities.length);

    Future<ShareableFile?> build(File entity) async {
      int size;
      try {
        size = await entity.length();
      } on FileSystemException {
        if (onUnreadable == null) rethrow;
        onUnreadable(entity.path);
        return null;
      }
      return ShareableFile(
        name: p.basename(entity.path),
        size: size,
        path: entity.path,
        relativePath: p.relative(entity.path, from: root.path),
        sourceRoot: root.path,
      );
    }

    // Stat in bounded batches so huge folders do not queue one pending
    // future per file.
    final keyed = <({String key, ShareableFile item})>[];
    for (var start = 0; start < fileEntities.length; start += batchSize) {
      checkCancelled();
      final end = (start + batchSize).clamp(0, fileEntities.length);
      final batch =
          await Future.wait(fileEntities.getRange(start, end).map(build));
      for (final item in batch) {
        if (item == null) continue;
        keyed.add((key: item.normalizedRelativePath.toLowerCase(), item: item));
      }
    }

    keyed.sort((a, b) {
      final byPath = a.key.compareTo(b.key);
      if (byPath != 0) return byPath;
      return a.item.size.compareTo(b.item.size);
    });
    return [for (final entry in keyed) entry.item];
  }
}

/// Thrown by [ShareableFile.fromDirectory] when its scan is cancelled.
class DirectoryScanCancelledException implements Exception {
  @override
  String toString() => 'DirectoryScanCancelledException';
}

String shareableFileSelectionKey(ShareableFile item) {
  final path = item.path?.trim();
  if (path != null && path.isNotEmpty) {
    // Explorer and directory traversal may spell the same Windows path with
    // different separators. Compare normalized absolute paths for deduplication.
    return 'path:${p.normalize(p.absolute(path))}';
  }

  return 'fallback:${item.normalizedRelativePath}:${item.size}';
}

/// Drops files whose selection key is already in [existing] or earlier in
/// [files]; each dropped file is passed to [onSkipped].
List<ShareableFile> uniqueShareableFiles(
  Iterable<ShareableFile> files, {
  Iterable<ShareableFile> existing = const [],
  void Function(ShareableFile file)? onSkipped,
}) {
  final seenKeys = existing.map(shareableFileSelectionKey).toSet();
  final uniqueFiles = <ShareableFile>[];

  for (final file in files) {
    final key = shareableFileSelectionKey(file);
    if (seenKeys.add(key)) {
      uniqueFiles.add(file);
    } else {
      onSkipped?.call(file);
    }
  }

  return uniqueFiles;
}
