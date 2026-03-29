import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/shared/models/shareable_file.dart';
import 'package:unishare_app/shared/utils/file_size_formatter.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_card.dart';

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
  String get countLabel => fileCount == 1 ? '1 file' : '$fileCount files';
  String get sizeLabel => FileSizeFormatter.format(totalBytes);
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
  return path == null || path.isEmpty || file.size <= 0;
}

class FileSelectionComposerSummary extends StatelessWidget {
  const FileSelectionComposerSummary({super.key, required this.controller});

  final RemoteShareController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final summary = summarizeSelectedFiles(controller.selectedFiles);
      final theme = Theme.of(context);
      final message = summary.hasFiles
          ? 'Selected ${summary.countLabel} | Total ${summary.sizeLabel}'
          : 'Pick files first, then choose a target.';

      return AppCard(
        borderRadius: 24,
        color: theme.cardColor.withValues(alpha: summary.hasFiles ? 1 : 0.96),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    summary.hasFiles
                        ? Icons.inventory_2_rounded
                        : Icons.upload_file_rounded,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    summary.hasFiles
                        ? 'Ready for target selection'
                        : 'Build your send queue',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (summary.hasFiles)
                  _SummaryPill(
                    label: summary.countLabel,
                    color: AppTheme.primaryColor.withValues(alpha: 0.12),
                    textColor: AppTheme.primaryColor,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.76),
                height: 1.35,
              ),
            ),
            if (summary.hasInvalidFiles) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color:
                      theme.colorScheme.errorContainer.withValues(alpha: 0.28),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_rounded,
                      color: theme.colorScheme.error,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        '${summary.invalidCount} file(s) are missing a path or are zero bytes. Remove them or replace them before sending.',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () {
                    controller.selectedFiles
                        .removeWhere(isInvalidSelectionFile);
                  },
                  icon: const Icon(Icons.cleaning_services_rounded),
                  label: const Text('Remove invalid files'),
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}

class _SummaryPill extends StatelessWidget {
  const _SummaryPill({
    required this.label,
    required this.color,
    required this.textColor,
  });

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w800,
            ),
      ),
    );
  }
}
