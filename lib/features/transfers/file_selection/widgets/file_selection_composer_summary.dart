import 'package:zap/shared/models/transfer_limits.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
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
  String get countLabel =>
      AppCopy.count(fileCount, 'uiFileCountOne', 'uiFileCountMany');

  /// Too big for a friend to receive over the internet.
  bool get exceedsFriendInternetLimit =>
      totalBytes > friendInternetSendLimitBytes;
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

/// Header subtitle: "Build your send queue" / "Ready for target selection".
String fileSelectionStageLabel(FileSelectionSummary summary) =>
    summary.hasFiles ? AppCopy.text('uif4acc73a') : AppCopy.text('ui74a0ae7');

/// Bottom-bar hint under the count: selection total or the empty prompt.
String fileSelectionMessage(FileSelectionSummary summary) => summary.hasFiles
    ? AppCopy.text('uifee74d6e', [summary.countLabel, summary.sizeLabel])
    : AppCopy.text('uib27e438d');

/// Raised metrics card (Files / Size / Estimated) from the redesign.
class FileSelectionComposerSummary extends StatelessWidget {
  const FileSelectionComposerSummary({super.key, required this.controller});

  final RemoteShareWorkflow controller;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final summary = summarizeSelectedFiles(controller.selectedFiles);
      return DecoratedBox(
        decoration: BoxDecoration(
          color: AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.r20),
          border: Border.all(color: AppTokens.subtleBorderFor(context)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.space16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: _SummaryMetric(
                      label: AppCopy.text('uie71d1b30'),
                      value: summary.hasFiles
                          ? summary.validCount.toString()
                          : '0',
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      label: AppCopy.text('uia6478e7c'),
                      value: summary.hasFiles ? summary.sizeLabel : '0 KB',
                    ),
                  ),
                  Expanded(
                    child: _SummaryMetric(
                      label: AppCopy.text('ui7914d749'),
                      value: summary.estimatedTimeLabel,
                    ),
                  ),
                ],
              ),
              if (summary.showsTimeRange) ...[
                const SizedBox(height: AppTokens.space12),
                _InfoRow(
                    icon: LucideIcons.info, text: AppCopy.text('ui48d3f4c1')),
              ],
              if (summary.exceedsFriendInternetLimit) ...[
                const SizedBox(height: AppTokens.space12),
                _InfoRow(
                  icon: LucideIcons.info,
                  text: AppCopy.text('uiFriendInternetLimitNote',
                      [FileSizeFormatter.format(friendInternetSendLimitBytes)]),
                ),
              ],
              if (summary.hasInvalidFiles) ...[
                const SizedBox(height: AppTokens.space12),
                _InvalidFilesNotice(
                  invalidCount: summary.invalidCount,
                  onRemove: () => controller.selectedFiles
                      .removeWhere(isInvalidSelectionFile),
                ),
              ],
            ],
          ),
        ),
      );
    });
  }
}

class _InvalidFilesNotice extends StatelessWidget {
  const _InvalidFilesNotice({
    required this.invalidCount,
    required this.onRemove,
  });

  final int invalidCount;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final danger = AppTokens.dangerFor(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: danger.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(AppTokens.r12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(LucideIcons.triangle_exclamation_point,
                    size: 18, color: danger),
                const SizedBox(width: AppTokens.space8),
                Expanded(
                  child: Text(
                    AppCopy.count(
                        invalidCount, 'uiMissingPathOne', 'uid7a29917'),
                    style: AppTokens.bodyMd.copyWith(
                      color: danger,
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
              onTap: onRemove,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTokens.bodyMd.copyWith(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: AppTokens.mutedTextFor(context),
          ),
        ),
        const SizedBox(height: AppTokens.space2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTokens.titleLg.copyWith(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
            fontFeatures: AppTokens.tabularNums,
          ),
        ),
      ],
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.mutedTextFor(context);
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Icon(icon, size: 16, color: muted),
      const SizedBox(width: AppTokens.space8),
      Expanded(
        child: Text(text,
            style: AppTokens.bodyMd.copyWith(fontSize: 13, color: muted)),
      ),
    ]);
  }
}
