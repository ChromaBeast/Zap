import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:zap/shared/models/shareable_file.dart';

class DesktopLaunchSelection {
  final files = <ShareableFile>[];
  final unreadable = <String>[];

  static Future<DesktopLaunchSelection> fromPaths(
      Iterable<String> paths) async {
    final result = DesktopLaunchSelection();
    for (final path in paths.toSet()) {
      try {
        final type = await FileSystemEntity.type(path, followLinks: false);
        final candidates = type == FileSystemEntityType.directory
            ? await ShareableFile.fromDirectory(path,
                onUnreadable: result.unreadable.add)
            : type == FileSystemEntityType.file
                ? [
                    ShareableFile(
                        name: p.basename(path),
                        size: await File(path).length(),
                        path: path)
                  ]
                : <ShareableFile>[];
        if (type != FileSystemEntityType.directory && candidates.isEmpty) {
          result.unreadable.add(path);
        }
        for (final candidate in candidates) {
          try {
            final handle = await File(candidate.path!).open();
            await handle.close();
            result.files.add(candidate);
          } on FileSystemException {
            result.unreadable.add(candidate.path!);
          }
        }
      } on FileSystemException {
        result.unreadable.add(path);
      }
    }
    final unique = uniqueShareableFiles(result.files);
    result.files
      ..clear()
      ..addAll(unique);
    return result;
  }
}
