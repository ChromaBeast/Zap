part of 'transfer_progress_item.dart';

/// Progress bar and speed / byte metrics row for active transfers.
class _TransferProgressItemMetrics extends StatelessWidget {
  const _TransferProgressItemMetrics({
    required this.transfer,
    required this.accentColor,
    required this.colorScheme,
  });

  final ActiveTransfer transfer;
  final Color accentColor;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final progress = transfer.progress.clamp(0.0, 1.0);
    final metrics = _buildTransferProgressMetrics(transfer);
    final batchCount = transfer.batchCount ?? 0;
    final batchIndex = transfer.batchIndex ?? 0;
    final showBatch = batchCount > 1 && batchIndex > 0;
    final indeterminate = progress == 0 &&
        (transfer.phase == TransferUiPhase.preparing ||
            transfer.phase == TransferUiPhase.waiting ||
            transfer.phase == TransferUiPhase.transferring);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppTokens.space12),
        if (!indeterminate || showBatch) ...[
          Row(
            children: [
              if (showBatch)
                Text(
                  AppCopy.text('ui7e289577',
                      [(batchIndex).toString(), (batchCount).toString()]),
                  style: TextStyle(
                    fontSize: 12,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              const Spacer(),
              if (!indeterminate)
                Text(
                  '${(progress * 100).clamp(0, 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: accentColor,
                    fontFeatures: AppTokens.tabularNums,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppTokens.space4),
        ],
        if (indeterminate)
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTokens.r20),
            child: LinearProgressIndicator(
              minHeight: 5,
              color: accentColor,
              backgroundColor: AppTokens.elevatedFor(context),
            ),
          )
        else
          AppProgressBar(
            value: progress,
            height: 5.0,
            color: accentColor,
            backgroundColor: AppTokens.elevatedFor(context),
            animate: true,
          ),
        const SizedBox(height: AppTokens.space8),
        Wrap(
          spacing: AppTokens.space12,
          runSpacing: AppTokens.space4,
          children: [
            if (metrics.bytesLabel.isNotEmpty)
              _metricText(metrics.bytesLabel, colorScheme.onSurfaceVariant),
            if (metrics.speedLabel.isNotEmpty)
              _metricText(metrics.speedLabel, accentColor, strong: true),
            if (metrics.etaLabel.isNotEmpty)
              _metricText(metrics.etaLabel, accentColor, strong: true),
            if (transfer.phase == TransferUiPhase.waiting &&
                transfer.queuePosition != null &&
                transfer.queuePosition! > 0)
              _metricText(
                  AppCopy.text(
                      'uiQueuePosition', ['${transfer.queuePosition}']),
                  colorScheme.onSurfaceVariant),
          ],
        ),
      ],
    );
  }

  Widget _metricText(String label, Color color, {bool strong = false}) => Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: strong ? FontWeight.w600 : FontWeight.w400,
          color: color,
          fontFeatures: AppTokens.tabularNums,
        ),
      );
}
