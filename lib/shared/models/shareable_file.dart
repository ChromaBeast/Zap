import 'dart:io' show Directory, File;

import 'package:file_picker/file_picker.dart';
import 'package:path/path.dart' as p;

class ShareableFile {
  ShareableFile({
    required this.file,
    String? relativePath,
    this.sourceRoot,
  }) : relativePath = relativePath ?? file.name;

  final PlatformFile file;
  final String relativePath;
  final String? sourceRoot;

  String get name => file.name;
  String get fileName => file.name;
  int get size => file.size;
  String? get path => file.path;
  bool get cameFromDirectory => sourceRoot != null;

  String get normalizedRelativePath {
    final parts =
        p.split(relativePath).where((part) => part.isNotEmpty).toList();
    return parts.isEmpty ? file.name : p.posix.joinAll(parts);
  }

  String get displayPath =>
      cameFromDirectory ? normalizedRelativePath : file.name;

  ShareableFile copyWith({
    PlatformFile? file,
    String? relativePath,
    String? sourceRoot,
  }) {
    return ShareableFile(
      file: file ?? this.file,
      relativePath: relativePath ?? this.relativePath,
      sourceRoot: sourceRoot ?? this.sourceRoot,
    );
  }

  factory ShareableFile.fromPlatformFile(PlatformFile file) {
    return ShareableFile(file: file);
  }

  static Future<List<ShareableFile>> fromDirectory(String directoryPath) async {
    final root = Directory(directoryPath);
    if (!await root.exists()) {
      return const <ShareableFile>[];
    }

    final fileEntities = <File>[];
    await for (final entity in root.list(recursive: true, followLinks: false)) {
      if (entity is File) {
        fileEntities.add(entity);
      }
    }

    // Parallelize file.length() stats and ShareableFile building
    final items = await Future.wait(fileEntities.map((entity) async {
      final fileName = p.basename(entity.path);
      final relativePath = p.relative(entity.path, from: root.path);
      final size = await entity.length();
      return ShareableFile(
        file: PlatformFile(
          name: fileName,
          size: size,
          path: entity.path,
        ),
        relativePath: relativePath,
        sourceRoot: root.path,
      );
    }));

    // Sort with cached lowercase normalizedRelativePath keys
    final cachedKeys = <ShareableFile, String>{};
    for (final item in items) {
      cachedKeys[item] = item.normalizedRelativePath.toLowerCase();
    }

    items.sort((a, b) {
      final keyA = cachedKeys[a]!;
      final keyB = cachedKeys[b]!;
      final byPath = keyA.compareTo(keyB);
      if (byPath != 0) return byPath;
      return a.size.compareTo(b.size);
    });
    return items;
  }
}

String shareableFileSelectionKey(ShareableFile item) {
  final path = item.path?.trim();
  if (path != null && path.isNotEmpty) {
    return 'path:$path';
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
