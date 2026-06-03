import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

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

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final summary = summarizeSelectedFiles(controller.selectedFiles);
      final message = summary.hasFiles
          ? 'Selected ${summary.countLabel} - total ${summary.sizeLabel}'
          : 'Pick files first, then choose a target.';

      return ZapCard(
        elevated: summary.hasFiles,
        glow: summary.hasFiles ? ZapTokens.signalBlue : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ZapFileGlyph(
                  mimeType: summary.hasFiles
                      ? 'application/octet-stream'
                      : 'application/upload',
                  size: 42,
                  glow: summary.hasFiles,
                ),
                const SizedBox(width: ZapTokens.space12),
                Expanded(
                  child: Text(
                    summary.hasFiles
                        ? 'Ready for target selection'
                        : 'Build your send queue',
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (summary.hasFiles)
                  ZapChip(
                    label: summary.countLabel,
                    isSelected: true,
                  ),
              ],
            ),
            const SizedBox(height: ZapTokens.space12),
            Text(
              message,
              style: ZapTokens.bodyMd.copyWith(
                color: ZapTokens.mutedTextFor(context),
              ),
            ),
            if (summary.hasInvalidFiles) ...[
              const SizedBox(height: ZapTokens.space12),
              ZapCard(
                glow: ZapTokens.signalRose,
                elevated: false,
                padding: const EdgeInsets.all(ZapTokens.space12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.alertTriangle,
                          color: ZapTokens.signalRose,
                        ),
                        const SizedBox(width: ZapTokens.space8),
                        Expanded(
                          child: Text(
                            '${summary.invalidCount} file(s) are missing a path or are zero bytes. Remove them or replace them before sending.',
                            style: ZapTokens.bodyMd.copyWith(
                              color: ZapTokens.signalRose,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: ZapTokens.space8),
                    ZapButton(
                      label: 'Remove invalid files',
                      icon: LucideIcons.trash2,
                      variant: ZapButtonVariant.ghost,
                      size: ZapButtonSize.sm,
                      onTap: () {
                        controller.selectedFiles
                            .removeWhere(isInvalidSelectionFile);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
    });
  }
}
