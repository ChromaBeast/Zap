import 'package:zap/shared/models/shareable_file.dart';

enum SelectionSortMode {
  name,
  size,
}

enum SelectionGroupMode {
  none,
  type,
  folder,
}

class SelectionDedupeSummary {
  const SelectionDedupeSummary({
    this.skippedCount = 0,
    this.skippedNames = const [],
  });

  final int skippedCount;
  final List<String> skippedNames;
}

class SelectionPreviewState {
  const SelectionPreviewState({
    this.file,
    this.isOpen = false,
  });

  final ShareableFile? file;
  final bool isOpen;
}
