import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

class HistoryStatusDiagnosticCard extends StatelessWidget {
  const HistoryStatusDiagnosticCard({
    super.key,
    required this.item,
    this.metadata,
  });

  final TransferHistoryTableData item;
  final TransferHistoryMetadata? metadata;

  @override
  Widget build(BuildContext context) {
    final status = item.status.trim().toLowerCase();
    final isCompleted = status == 'completed';
    final isCancelled = status == 'cancelled';
    final isFailed = status == 'failed' ||
        status.contains('failed') ||
        status.contains('timeout');

    final tone = isCompleted
        ? HistoryTone.success
        : (isCancelled ? HistoryTone.neutral : HistoryTone.danger);
    final fg = tone.fg(context);

    final statusText = isCompleted
        ? AppCopy.text('uiec88aab2')
        : (isCancelled
            ? AppCopy.text('uia62b09bc')
            : AppCopy.text('ui5579c3d4'));

    final detail = metadata?.detail ??
        (isCancelled
            ? 'Transfer was cancelled.'
            : (isFailed ? 'Transfer failed to complete.' : null));

    final route = metadata?.routeLabel ?? '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space16),
      decoration: BoxDecoration(
        color: tone.tint(context),
        borderRadius: BorderRadius.circular(AppTokens.r20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTokens.elevatedSurfaceFor(context),
              borderRadius: BorderRadius.circular(AppTokens.r12),
            ),
            child: Icon(
              isCompleted
                  ? Icons.check_circle_outline_rounded
                  : (isCancelled
                      ? Icons.cancel_outlined
                      : Icons.error_outline_rounded),
              color: fg,
              size: 22,
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        statusText,
                        style: AppTokens.titleMd.copyWith(color: fg),
                      ),
                    ),
                    if (route.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTokens.elevatedSurfaceFor(context),
                          borderRadius: BorderRadius.circular(AppTokens.rFull),
                        ),
                        child: Text(
                          route,
                          style: AppTokens.label.copyWith(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: AppTokens.mutedTextFor(context),
                          ),
                        ),
                      ),
                  ],
                ),
                if (detail != null && detail.isNotEmpty) ...[
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    detail,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.textFor(context),
                      height: 1.4,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
