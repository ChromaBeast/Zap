import 'package:file_picker/file_picker.dart';

String platformFileSelectionKey(PlatformFile file) {
  final path = file.path?.trim();
  if (path != null && path.isNotEmpty) {
    return 'path:$path';
  }

  return 'fallback:${file.name}:${file.size}';
}

List<PlatformFile> uniquePlatformFiles(
  Iterable<PlatformFile> files, {
  Iterable<PlatformFile> existing = const [],
}) {
  final seenKeys = existing.map(platformFileSelectionKey).toSet();
  final uniqueFiles = <PlatformFile>[];

  for (final file in files) {
    final key = platformFileSelectionKey(file);
    if (seenKeys.add(key)) {
      uniqueFiles.add(file);
    }
  }

  return uniqueFiles;
}
