import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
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

    final color = isCompleted
        ? AppTokens.signalGreen
        : (isCancelled ? AppTokens.signalAmber : AppTokens.signalRose);

    final statusText = isCompleted
        ? AppCopy.text('uiec88aab2')
        : (isCancelled
            ? AppCopy.text('uia62b09bc')
            : AppCopy.text('ui5579c3d4'));

    final detail = metadata?.detail ??
        (isCancelled
            ? 'Transfer was cancelled.'
            : (isFailed ? 'Transfer failed to complete.' : null));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withValues(alpha: 0.25),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isCompleted
                    ? Icons.check_circle_outline_rounded
                    : (isCancelled
                        ? Icons.cancel_outlined
                        : Icons.error_outline_rounded),
                color: color,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                statusText,
                style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
              if (metadata?.routeLabel != null &&
                  metadata!.routeLabel.isNotEmpty) ...[
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    metadata!.routeLabel,
                    style: TextStyle(
                      color: color,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ],
          ),
          if (detail != null && detail.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              detail,
              style: TextStyle(
                color: Theme.of(context)
                    .colorScheme
                    .onSurface
                    .withValues(alpha: 0.85),
                fontSize: 13,
                height: 1.35,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
