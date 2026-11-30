import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget_parts.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';

class HistoryBatchItemWidget extends StatelessWidget {
  const HistoryBatchItemWidget({
    super.key,
    required this.items,
    this.metadata,
    this.rounded = false,
  });

  final List<TransferHistoryTableData> items;
  final TransferHistoryMetadata? metadata;

  /// Desktop flat list: rounded hit area instead of a section-card row.
  final bool rounded;

  @override
  Widget build(BuildContext context) {
    final controller = Zap.maybeFind<HistoryFeatureState>();
    final totalSize = items.fold<int>(0, (sum, item) => sum + item.fileSize);
    final presentation =
        historyStatusPresentationForBatch(items, metadata: metadata);
    final title = metadata?.receiverLabel ??
        metadata?.senderLabel ??
        items.first.userOrDeviceName;

    return Material(
      color: Colors.transparent,
      borderRadius: rounded ? BorderRadius.circular(AppTokens.r16) : null,
      clipBehavior: rounded ? Clip.antiAlias : Clip.none,
      child: InkWell(
        onTap: () => TransferProofSheet.showForBatch(title, items, metadata),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          child: Row(
            children: [
              const HistoryIconTile(
                icon: Icons.folder_outlined,
                tone: HistoryTone.info,
              ),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppCopy.text('ui9a89f696', [(items.length).toString()]),
                      style: AppTokens.titleMd.copyWith(
                        color: AppTokens.textFor(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: AppTokens.space4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        _MiniBadge(
                            label: metadata?.routeLabel ??
                                AppCopy.text('uicc200e59')),
                        _MiniBadge(
                          label: metadata?.encrypted == true
                              ? AppCopy.text('uif333e253')
                              : AppCopy.text('ui538b10e9'),
                        ),
                        if (controller != null)
                          InkWell(
                            borderRadius:
                                BorderRadius.circular(AppTokens.rFull),
                            onTap: () =>
                                controller.resendBatch(metadata?.batchId),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 4, vertical: 2),
                              child: Text(
                                AppCopy.text('ui38781f66'),
                                style: AppTokens.bodyMd.copyWith(
                                  color: AppTokens.accentFor(context),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              HistoryItemTrailing(
                sizeBytes: totalSize,
                statusLabel: presentation.label,
                tone: historyToneForColor(presentation.color),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  const _MiniBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: AppTokens.space8, vertical: 3),
      decoration: BoxDecoration(
        color: AppTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Text(
        label,
        style: AppTokens.label.copyWith(
          color: AppTokens.mutedTextFor(context),
          fontWeight: FontWeight.w500,
          fontSize: 12,
        ),
      ),
    );
  }
}
