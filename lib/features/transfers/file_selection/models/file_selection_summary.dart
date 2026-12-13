import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/models/transfer_limits.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

/// Count, size and validity of the files picked on Select files.
class FileSelectionSummary {
  const FileSelectionSummary({
    required this.fileCount,
    required this.totalBytes,
    required this.invalidCount,
  });

  final int fileCount;
  final int totalBytes;
  final int invalidCount;

  bool get hasFiles => fileCount > 0;
  bool get hasInvalidFiles => invalidCount > 0;
  bool get canSend => hasFiles && !hasInvalidFiles;
  int get validCount => fileCount - invalidCount;
  String get countLabel =>
      AppCopy.count(fileCount, 'uiFileCountOne', 'uiFileCountMany');

  /// Too big for a friend to receive over the internet.
  bool get exceedsFriendInternetLimit =>
      totalBytes > friendInternetSendLimitBytes;
  String get sizeLabel => FileSizeFormatter.format(totalBytes);

  /// "3 files · 48 MB", shown next to Choose recipient.
  String get totalLabel => '$countLabel · $sizeLabel';
}

FileSelectionSummary summarizeSelectedFiles(Iterable<ShareableFile> files) {
  var totalBytes = 0;
  var invalidCount = 0;
  var fileCount = 0;
  for (final file in files) {
    fileCount += 1;
    totalBytes += file.size;
    if (isInvalidSelectionFile(file)) {
      invalidCount += 1;
    }
  }
  return FileSelectionSummary(
    fileCount: fileCount,
    totalBytes: totalBytes,
    invalidCount: invalidCount,
  );
}

bool isInvalidSelectionFile(ShareableFile file) {
  final path = file.path?.trim();
  // Zero bytes is a real file (e.g. .gitkeep); only a negative size is bogus.
  return path == null || path.isEmpty || file.size < 0;
}

/// Header subtitle: "Build your send queue" / "Ready for target selection".
String fileSelectionStageLabel(FileSelectionSummary summary) =>
    summary.hasFiles ? AppCopy.text('uif4acc73a') : AppCopy.text('ui74a0ae7');
