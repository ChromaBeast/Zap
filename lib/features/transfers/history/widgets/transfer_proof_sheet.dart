import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/widgets/widgets.dart';

class TransferProofSheet extends StatelessWidget {
  const TransferProofSheet({
    super.key,
    required this.title,
    required this.entries,
    required this.metadata,
  });

  final String title;
  final List<TransferHistoryTableData> entries;
  final TransferHistoryMetadata? metadata;

  static void showForEntry(
    TransferHistoryTableData entry,
    HistoryFeatureState controller,
  ) {
    Zap.bottomSheet(
      TransferProofSheet(
        title: entry.fileName,
        entries: [entry],
        metadata: controller.metadataFor(entry),
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  static void showForBatch(
    String title,
    List<TransferHistoryTableData> entries,
    TransferHistoryMetadata? metadata,
  ) {
    Zap.bottomSheet(
      TransferProofSheet(
        title: title,
        entries: entries,
        metadata: metadata,
      ),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final totalBytes =
        entries.fold<int>(0, (sum, entry) => sum + entry.fileSize);
    final batchMode = entries.length > 1;
    final theme = Theme.of(context);
    final primaryEntry = entries.first;

    final status = primaryEntry.status.toLowerCase();
    final isFailed = status == 'failed' ||
        status == 'cancelled' ||
        status == 'timedout' ||
        status == 'timeout';

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Zap.height * 0.85),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const BottomSheetDragHandle(),
            Text(
              batchMode
                  ? AppCopy.text('ui8300979f')
                  : AppCopy.text('uiee83229e'),
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Flexible(
              child: Container(
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(
                      color: theme.dividerColor.withValues(alpha: 0.08)),
                ),
                padding: const EdgeInsets.all(20),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildHeader(theme, totalBytes, isFailed),
                      const SizedBox(height: 20),
                      _buildPillInfo(theme, primaryEntry),
                      if (isFailed) ...[
                        const SizedBox(height: 12),
                        AppSignalBuilder(() {
                          final isEnabled =
                              controller.isAutoResumeEnabled(primaryEntry.id);
                          return AppToggle(
                            label: AppCopy.text('uiaf6bd13a'),
                            subtitle: AppCopy.text('ui53557dd'),
                            value: isEnabled,
                            onChanged: (_) =>
                                controller.toggleAutoResume(primaryEntry.id),
                          );
                        }),
                      ],
                      if (batchMode) ...[
                        const Divider(height: 32),
                        _buildFileList(theme, entries),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            _buildActions(context, controller, batchMode),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, int totalBytes, bool isFailed) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: (isFailed ? AppTokens.signalRose : AppTokens.successStrong)
                .withValues(alpha: 0.12),
          ),
          child: Icon(
            isFailed ? Icons.error_outline_rounded : Icons.check_circle_rounded,
            color: isFailed ? AppTokens.signalRose : AppTokens.successStrong,
            size: 36,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          FileSizeFormatter.format(totalBytes),
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            fontFeatures: AppTokens.tabularNums,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          isFailed ? AppCopy.text('ui8f6e8163') : AppCopy.text('uic5f11e28'),
          style: theme.textTheme.labelMedium?.copyWith(
            color: isFailed ? AppTokens.signalRose : AppTokens.successStrong,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _buildPillInfo(ThemeData theme, TransferHistoryTableData entry) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: theme.dividerColor.withValues(alpha: 0.03),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
              entry.isSender
                  ? AppCopy.text('ui1b927d2')
                  : AppCopy.text('ui72ad2498'),
              style: theme.textTheme.bodyMedium),
          Text(
            entry.userOrDeviceName,
            style: theme.textTheme.bodyMedium
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildFileList(ThemeData theme, List<TransferHistoryTableData> list) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) => const Divider(height: 16),
      itemBuilder: (context, index) {
        final entry = list[index];
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                entry.fileName,
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            Text(
              FileSizeFormatter.format(entry.fileSize),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                fontFeatures: AppTokens.tabularNums,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildActions(
      BuildContext context, HistoryFeatureState controller, bool batchMode) {
    return Row(
      children: [
        Expanded(
          child: AppButton(
            onTap: () {
              Zap.back();
              Zap.toNamed(AppRoutes.fileDetails, arguments: entries.first);
            },
            label: AppCopy.text('ui136a35ae'),
            variant: AppButtonVariant.secondary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: AppButton(
            onTap: () async {
              Zap.back();
              if (batchMode) {
                await controller.resendBatch(metadata?.batchId);
              } else {
                await controller.resendEntry(entries.first);
              }
            },
            label: batchMode
                ? AppCopy.text('ui38781f66')
                : AppCopy.text('ui121c8c1e'),
            variant: AppButtonVariant.primary,
          ),
        ),
      ],
    );
  }
}
