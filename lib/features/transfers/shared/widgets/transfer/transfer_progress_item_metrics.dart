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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppTokens.space8),
        AppProgressBar(
          value: progress,
          height: 5.0,
          color: accentColor,
          backgroundColor: AppTokens.elevatedFor(context),
          animate: true,
        ),
        const SizedBox(height: AppTokens.space4),
        Row(
          children: [
            Expanded(
              child: Text(
                metrics.bytesLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  color: colorScheme.onSurfaceVariant,
                  fontFeatures: AppTokens.tabularNums,
                ),
              ),
            ),
            if (metrics.speedLabel.isNotEmpty) ...[
              const SizedBox(width: AppTokens.space8),
              Text(
                metrics.speedLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: accentColor,
                  fontFeatures: AppTokens.tabularNums,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
