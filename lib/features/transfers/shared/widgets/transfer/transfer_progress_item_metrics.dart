part of 'transfer_progress_item.dart';

/// Progress bar and speed / byte metrics row for active transfers.
class _TransferProgressItemMetrics extends StatelessWidget {
  const _TransferProgressItemMetrics({
    required this.transfer,
    required this.accentColor,
    this.etaState,
  });

  final ActiveTransfer transfer;
  final Color accentColor;
  final TransferEtaState? etaState;

  @override
  Widget build(BuildContext context) {
    final progress = transfer.progress.clamp(0.0, 1.0);
    final muted = AppTokens.mutedTextFor(context);
    final strongText = transfer.phase == TransferUiPhase.failed
        ? AppTokens.dangerFor(context)
        : AppTokens.accentFor(context);
    final metrics = _buildTransferProgressMetrics(transfer, etaState);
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
                _MetricText(
                  AppCopy.text('ui7e289577',
                      [(batchIndex).toString(), (batchCount).toString()]),
                  color: muted,
                  tabular: false,
                ),
              const Spacer(),
              if (!indeterminate)
                _MetricText(
                  '${(progress * 100).clamp(0, 100).toInt()}%',
                  color: strongText,
                  fontWeight: FontWeight.w600,
                ),
            ],
          ),
          const SizedBox(height: AppTokens.space4),
        ],
        _TransferBar(
          value: indeterminate ? null : progress,
          color: accentColor,
        ),
        const SizedBox(height: AppTokens.space8),
        Wrap(
          spacing: AppTokens.space12,
          runSpacing: AppTokens.space4,
          children: [
            if (metrics.bytesLabel.isNotEmpty)
              _MetricText(metrics.bytesLabel, color: muted),
            if (metrics.speedLabel.isNotEmpty)
              _MetricText(metrics.speedLabel, color: strongText),
            if (metrics.etaLabel.isNotEmpty)
              _MetricText(metrics.etaLabel, color: strongText),
            if (transfer.phase == TransferUiPhase.waiting &&
                transfer.queuePosition != null &&
                transfer.queuePosition! > 0)
              _MetricText(
                AppCopy.text('uiQueuePosition', ['${transfer.queuePosition}']),
                color: muted,
              ),
          ],
        ),
      ],
    );
  }
}

/// Progress bar; [value] null shows the indeterminate bar.
class _TransferBar extends StatelessWidget {
  const _TransferBar({required this.value, required this.color});

  final double? value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final value = this.value;
    if (value == null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(AppTokens.r20),
        child: LinearProgressIndicator(
          minHeight: 6,
          color: color,
          backgroundColor: AppTokens.elevatedFor(context),
        ),
      );
    }
    return AppProgressBar(
      value: value,
      height: 6.0,
      color: color,
      backgroundColor: AppTokens.elevatedFor(context),
      animate: true,
    );
  }
}

/// 12pt metric label.
class _MetricText extends StatelessWidget {
  const _MetricText(
    this.label, {
    required this.color,
    this.fontWeight = FontWeight.w500,
    this.tabular = true,
  });

  final String label;
  final Color color;
  final FontWeight fontWeight;
  final bool tabular;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: AppTokens.fontFamily,
        fontSize: 12,
        fontWeight: fontWeight,
        color: color,
        fontFeatures: tabular ? AppTokens.tabularNums : null,
      ),
    );
  }
}
