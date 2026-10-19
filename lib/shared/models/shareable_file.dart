import 'dart:io' show Directory, File, FileSystemException;
import 'share_content_kind.dart';
export 'share_content_kind.dart';

import 'package:file_picker/file_picker.dart';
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
    final size = await file.length();
    return ShareableFile(
      name: file.name,
      size: size ?? file.lengthSync() ?? 0,
      path: file.path,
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

  static Future<List<ShareableFile>> fromDirectory(String directoryPath,
      {void Function(String)? onUnreadable}) async {
    final root = Directory(directoryPath);
    if (!await root.exists()) {
      return const <ShareableFile>[];
    }

    final fileEntities = <File>[];
    final entities = root.list(recursive: true, followLinks: false);
    await for (final entity in onUnreadable == null
        ? entities
        : entities.handleError((Object error) => onUnreadable(directoryPath))) {
      if (entity is File) {
        fileEntities.add(entity);
      }
    }

    // Parallelize file.length() stats and ShareableFile building
    final items = await Future.wait(fileEntities.map((entity) async {
      final fileName = p.basename(entity.path);
      final relativePath = p.relative(entity.path, from: root.path);
      int size;
      try {
        size = await entity.length();
      } on FileSystemException {
        if (onUnreadable == null) rethrow;
        onUnreadable(entity.path);
        return null;
      }
      return ShareableFile(
        name: fileName,
        size: size,
        path: entity.path,
        relativePath: relativePath,
        sourceRoot: root.path,
      );
    }));

    // Sort with cached lowercase normalizedRelativePath keys
    final readableItems = items.whereType<ShareableFile>().toList();
    final cachedKeys = <ShareableFile, String>{};
    for (final item in readableItems) {
      cachedKeys[item] = item.normalizedRelativePath.toLowerCase();
    }

    readableItems.sort((a, b) {
      final keyA = cachedKeys[a]!;
      final keyB = cachedKeys[b]!;
      final byPath = keyA.compareTo(keyB);
      if (byPath != 0) return byPath;
      return a.size.compareTo(b.size);
    });
    return readableItems;
  }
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

List<ShareableFile> uniqueShareableFiles(
  Iterable<ShareableFile> files, {
  Iterable<ShareableFile> existing = const [],
}) {
  final seenKeys = existing.map(shareableFileSelectionKey).toSet();
  final uniqueFiles = <ShareableFile>[];

  for (final file in files) {
    final key = shareableFileSelectionKey(file);
    if (seenKeys.add(key)) {
      uniqueFiles.add(file);
    }
  }

  return uniqueFiles;
}
