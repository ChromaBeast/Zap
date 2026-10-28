import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/models/shareable_file.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/transfer_time_estimate.dart';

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
  String get estimatedTimeLabel =>
      hasFiles ? TransferTimeEstimate.rangeLabel(totalBytes) : '--';
  bool get showsTimeRange => estimatedTimeLabel.contains('–');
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

class FileSelectionComposerSummary extends StatelessWidget {
  const FileSelectionComposerSummary({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final summary = summarizeSelectedFiles(controller.selectedFiles);
      final message = summary.hasFiles
          ? AppCopy.text('uifee74d6e',
              [(summary.countLabel).toString(), (summary.sizeLabel).toString()])
          : AppCopy.text('uib27e438d');

      return AppCard(
        elevated: summary.hasFiles,
        glow: summary.hasFiles ? AppTokens.signalBlue : null,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AppFileGlyph(
                  mimeType: summary.hasFiles
                      ? 'application/octet-stream'
                      : 'application/upload',
                  size: 42,
                  glow: summary.hasFiles,
                ),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Text(
                    summary.hasFiles
                        ? AppCopy.text('uif4acc73a')
                        : AppCopy.text('ui74a0ae7'),
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (summary.hasFiles)
                  AppChip(
                    label: summary.countLabel,
                    isSelected: true,
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              message,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space12),
            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: AppCopy.text('uie71d1b30'),
                    value:
                        summary.hasFiles ? summary.validCount.toString() : '0',
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: _SummaryMetric(
                    label: AppCopy.text('uia6478e7c'),
                    value: summary.hasFiles ? summary.sizeLabel : '0 KB',
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: _SummaryMetric(
                    label: AppCopy.text('ui7914d749'),
                    value: summary.estimatedTimeLabel,
                  ),
                ),
              ],
            ),
            if (summary.showsTimeRange) ...[
              const SizedBox(height: AppTokens.space8),
              Text(
                AppCopy.text('ui48d3f4c1'),
                style: AppTokens.label.copyWith(
                  color: AppTokens.mutedTextFor(context),
                ),
              ),
            ],
            if (summary.hasInvalidFiles) ...[
              const SizedBox(height: AppTokens.space12),
              AppCard(
                glow: AppTokens.signalRose,
                elevated: false,
                padding: const EdgeInsets.all(AppTokens.space12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          LucideIcons.triangle_alert,
                          color: AppTokens.signalRose,
                        ),
                        const SizedBox(width: AppTokens.space8),
                        Expanded(
                          child: Text(
                            AppCopy.text('uid7a29917',
                                [(summary.invalidCount).toString()]),
                            style: AppTokens.bodyMd.copyWith(
                              color: AppTokens.signalRose,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space8),
                    AppButton(
                      label: AppCopy.text('uif99fb30d'),
                      icon: LucideIcons.trash,
                      variant: AppButtonVariant.ghost,
                      size: AppButtonSize.sm,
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

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppTokens.elevatedFor(context).withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(AppTokens.r12),
        border: Border.all(
          color: Theme.of(context).brightness == Brightness.dark
              ? AppTokens.border.withValues(alpha: 0.72)
              : AppTokens.lightBorder.withValues(alpha: 0.72),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTokens.label.copyWith(
                color: AppTokens.mutedTextFor(context),
              ),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
