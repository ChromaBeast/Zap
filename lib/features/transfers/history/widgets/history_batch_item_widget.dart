import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';

class HistoryBatchItemWidget extends StatelessWidget {
  const HistoryBatchItemWidget({
    super.key,
    required this.items,
    this.metadata,
  });

  final List<TransferHistoryTableData> items;
  final TransferHistoryMetadata? metadata;

  @override
  Widget build(BuildContext context) {
    final controller = Zap.maybeFind<HistoryFeatureState>();
    final totalSize = items.fold<int>(0, (sum, item) => sum + item.fileSize);
    final presentation =
        historyStatusPresentationForBatch(items, metadata: metadata);
    final statusColor = presentation.color;
    final title = metadata?.receiverLabel ??
        metadata?.senderLabel ??
        items.first.userOrDeviceName;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.r16),
        onTap: () => TransferProofSheet.showForBatch(title, items, metadata),
        child: Container(
          margin: const EdgeInsets.only(bottom: AppTokens.space12),
          padding: const EdgeInsets.all(AppTokens.space16),
          decoration: BoxDecoration(
            color: AppTokens.cardFor(context),
            borderRadius: BorderRadius.circular(AppTokens.r16),
            border: Border.all(
              color: AppTokens.borderFor(context),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppTokens.space8),
                decoration: BoxDecoration(
                  color: AppTokens.signalBlue.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppTokens.r12),
                ),
                child: const Icon(
                  Icons.folder_zip_rounded,
                  color: AppTokens.signalBlue,
                  size: 22,
                ),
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
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodyMd.copyWith(
                        color: AppTokens.mutedTextFor(context),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Wrap(
                      spacing: AppTokens.space8,
                      runSpacing: AppTokens.space4,
                      children: [
                        _MiniBadge(
                            label: metadata?.routeLabel ??
                                AppCopy.text('uicc200e59')),
                        _MiniBadge(
                          label: metadata?.encrypted == true
                              ? AppCopy.text('uif333e253')
                              : AppCopy.text('ui538b10e9'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppTokens.space8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(AppTokens.rFull),
                    ),
                    child: Text(
                      presentation.label,
                      style: AppTokens.label.copyWith(
                        color: statusColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    FileSizeFormatter.format(totalSize),
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontSize: 12,
                    ),
                  ),
                  if (controller != null) ...[
                    const SizedBox(height: AppTokens.space4),
                    GestureDetector(
                      onTap: () => controller.resendBatch(metadata?.batchId),
                      child: Text(
                        AppCopy.text('ui38781f66'),
                        style: AppTokens.bodyMd.copyWith(
                          color: AppTokens.signalBlue,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ],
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
        color: AppTokens.signalBlue.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Text(
        label,
        style: AppTokens.label.copyWith(
          color: AppTokens.signalBlue,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }
}
