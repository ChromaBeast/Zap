import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:path/path.dart' as p;

enum SelectionSortMode {
  manual,
  name,
  size,
  type,
  dateAdded,
}

enum SelectionGroupMode {
  none,
  type,
  path,
}

class SelectionDedupeSummary {
  const SelectionDedupeSummary({
    this.skippedCount = 0,
    this.skippedNames = const [],
  });

  final int skippedCount;
  final List<String> skippedNames;
}

/// Progress of a folder enumeration started from the file picker.
class FolderScanState {
  const FolderScanState({this.isScanning = false, this.filesFound = 0});

  final bool isScanning;
  final int filesFound;
}

class SelectionPreviewState {
  const SelectionPreviewState({
    this.file,
    this.isOpen = false,
  });

  final ShareableFile? file;
  final bool isOpen;
}

class SelectionFileGroup {
  const SelectionFileGroup({
    required this.label,
    required this.files,
  });

  final String label;
  final List<ShareableFile> files;
}

String selectionFileTypeLabel(ShareableFile file) {
  final dot = file.name.lastIndexOf('.');
  if (dot <= 0 || dot == file.name.length - 1) {
    return AppCopy.text('uicc200e59');
  }
  return file.name.substring(dot + 1).toUpperCase();
}

List<ShareableFile> sortSelectionFiles(
  Iterable<ShareableFile> files, {
  required SelectionSortMode mode,
  Map<String, int>? dateAddedOrder,
}) {
  final sorted = files.toList(growable: false);
  sorted.sort((left, right) {
    switch (mode) {
      case SelectionSortMode.manual:
        return 0;
      case SelectionSortMode.name:
        return left.name.toLowerCase().compareTo(right.name.toLowerCase());
      case SelectionSortMode.size:
        return right.size.compareTo(left.size);
      case SelectionSortMode.type:
        final byType = selectionFileTypeLabel(left)
            .compareTo(selectionFileTypeLabel(right));
        if (byType != 0) return byType;
        return left.name.toLowerCase().compareTo(right.name.toLowerCase());
      case SelectionSortMode.dateAdded:
        final leftRank = dateAddedOrder?[shareableFileSelectionKey(left)] ?? 0;
        final rightRank =
            dateAddedOrder?[shareableFileSelectionKey(right)] ?? 0;
        final byRank = rightRank.compareTo(leftRank);
        if (byRank != 0) return byRank;
        return left.name.toLowerCase().compareTo(right.name.toLowerCase());
    }
  });
  return sorted;
}

List<SelectionFileGroup> groupSelectionFiles(
  Iterable<ShareableFile> files, {
  required SelectionGroupMode mode,
}) {
  if (mode == SelectionGroupMode.none) {
    return [
      SelectionFileGroup(
          label: AppCopy.text('ui1ed50feb'), files: files.toList())
    ];
  }

  final grouped = <String, List<ShareableFile>>{};
  for (final file in files) {
    final key = switch (mode) {
      SelectionGroupMode.none => AppCopy.text('ui1ed50feb'),
      SelectionGroupMode.type => selectionFileTypeLabel(file),
      SelectionGroupMode.path => _selectionPathGroupLabel(file),
    };
    grouped.putIfAbsent(key, () => <ShareableFile>[]).add(file);
  }

  final labels = grouped.keys.toList()..sort();
  return labels
      .map((label) => SelectionFileGroup(label: label, files: grouped[label]!))
      .toList(growable: false);
}

String _selectionPathGroupLabel(ShareableFile file) {
  if (!file.cameFromDirectory) {
    return AppCopy.text('uiSelectionDirectPicks');
  }
  final dir = p.posix.dirname(file.normalizedRelativePath);
  if (dir == '.' || dir.isEmpty) {
    return AppCopy.text('uiSelectionRootFolder');
  }
  return dir;
}
