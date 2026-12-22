import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/models/transfer_outcome.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/surfaces/bottom_sheet_drag_handle.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    final primaryEntry = entries.first;

    final isFailed =
        parseTransferOutcome(primaryEntry.status)?.isFailure ?? false;

    return SafeArea(
      top: false,
      child: Container(
        constraints: BoxConstraints(maxHeight: Zap.height * 0.85),
        decoration: BoxDecoration(
          color: AppTokens.elevatedSurfaceFor(context),
          borderRadius:
              const BorderRadius.vertical(top: Radius.circular(AppTokens.r28)),
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const BottomSheetDragHandle(),
            _buildHeader(
              context,
              isFailed,
              batchMode
                  ? AppCopy.text('ui8300979f')
                  : AppCopy.text('uiee83229e'),
            ),
            const SizedBox(height: AppTokens.space20),
            Flexible(
              child: Container(
                decoration: historyCardDecoration(context),
                padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space16, vertical: 6),
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    children: [
                      _buildPillInfo(context, primaryEntry, totalBytes),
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
                        Divider(
                            height: 32,
                            color: AppTokens.subtleBorderFor(context)),
                        _buildFileList(context, entries),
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

  Widget _buildHeader(BuildContext context, bool isFailed, String subtitle) {
    final tone = isFailed ? HistoryTone.danger : HistoryTone.success;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Center(
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: tone.tint(context),
              shape: BoxShape.circle,
            ),
            child: Icon(
              isFailed
                  ? LucideIcons.circle_exclamation_point
                  : LucideIcons.circle_check,
              color: tone.fg(context),
              size: 30,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text(
          isFailed ? AppCopy.text('ui8f6e8163') : AppCopy.text('uic5f11e28'),
          textAlign: TextAlign.center,
          style: AppTokens.displayMd.copyWith(
            color: AppTokens.textFor(context),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          textAlign: TextAlign.center,
          style: AppTokens.bodyMd.copyWith(
            color: AppTokens.mutedTextFor(context),
          ),
        ),
      ],
    );
  }

  Widget _buildPillInfo(
      BuildContext context, TransferHistoryTableData entry, int totalBytes) {
    return Column(
      children: [
        _row(
          context,
          entry.isSender
              ? AppCopy.text('ui1b927d2')
              : AppCopy.text('ui72ad2498'),
          entry.userOrDeviceName,
        ),
        _row(context, AppCopy.text('uia6478e7c'),
            FileSizeFormatter.format(totalBytes)),
      ],
    );
  }

  /// Key 13 secondary / value 13/500, right-aligned.
  Widget _row(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space8),
      child: Row(
        children: [
          Text(label,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.mutedTextFor(context),
              )),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTokens.bodyMd.copyWith(
                fontWeight: FontWeight.w500,
                color: AppTokens.textFor(context),
                fontFeatures: AppTokens.tabularNums,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFileList(
      BuildContext context, List<TransferHistoryTableData> list) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: list.length,
      separatorBuilder: (_, __) =>
          Divider(height: 16, color: AppTokens.subtleBorderFor(context)),
      itemBuilder: (context, index) {
        final entry = list[index];
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                entry.fileName,
                style: AppTokens.bodyMd.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppTokens.textFor(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Text(
              FileSizeFormatter.format(entry.fileSize),
              style: AppTokens.bodyMd.copyWith(
                fontSize: 13,
                color: AppTokens.mutedTextFor(context),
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
