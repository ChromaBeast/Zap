import 'package:zap/l10n/app_copy.dart';
import 'package:path/path.dart' as p;

import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_models.dart';

/// Groups files by their directory structure for the accept dialog.
class AcceptDialogFileGroup {
  const AcceptDialogFileGroup({
    required this.label,
    required this.files,
    required this.isFolder,
  });

  final String label;
  final List<TransferAcceptFileOption> files;
  final bool isFolder;

  int get totalSize => files.fold<int>(0, (sum, f) => sum + f.size);
}

/// Builds folder-grouped file list from flat file options.
List<AcceptDialogFileGroup> buildAcceptDialogFileGroups(
  List<TransferAcceptFileOption> files,
) {
  if (files.length <= 1) {
    return [AcceptDialogFileGroup(label: '', files: files, isFolder: false)];
  }

  final hasRelativePaths = files.any(
    (f) => f.relativePath != null && f.relativePath!.contains('/'),
  );
  if (!hasRelativePaths) {
    return [AcceptDialogFileGroup(label: '', files: files, isFolder: false)];
  }

  final grouped = <String, List<TransferAcceptFileOption>>{};
  final ungrouped = <TransferAcceptFileOption>[];
  for (final file in files) {
    final rel = file.relativePath;
    if (rel != null && rel.contains('/')) {
      final dir = p.posix.dirname(rel);
      final topLevel = dir.split('/').first;
      grouped.putIfAbsent(topLevel, () => []).add(file);
    } else {
      ungrouped.add(file);
    }
  }

  final groups = <AcceptDialogFileGroup>[];
  final sortedKeys = grouped.keys.toList()..sort();
  for (final key in sortedKeys) {
    groups.add(AcceptDialogFileGroup(
      label: '$key/',
      files: grouped[key]!,
      isFolder: true,
    ));
  }
  if (ungrouped.isNotEmpty) {
    groups.add(AcceptDialogFileGroup(
      label: AppCopy.text('uif8f3c436'),
      files: ungrouped,
      isFolder: false,
    ));
  }

  return groups;
}

/// Returns the count of selected files within a group.
int countSelectedInGroup(
  AcceptDialogFileGroup group,
  Set<String> selectedFileIds,
) {
  return group.files.where((f) => selectedFileIds.contains(f.id)).length;
}
