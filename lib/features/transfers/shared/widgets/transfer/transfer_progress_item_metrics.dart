part of 'transfer_progress_item.dart';

/// Progress for an active transfer. The face shows only the percent and
/// time left (or a short state such as Calculating… or Stalled); bytes,
/// speed and file count appear when [showDetails] is true.
class _TransferProgressItemMetrics extends StatelessWidget {
  const _TransferProgressItemMetrics({
    required this.transfer,
    required this.accentColor,
    required this.showDetails,
    this.etaState,
  });

  final ActiveTransfer transfer;
  final Color accentColor;
  final bool showDetails;
  final TransferEtaState? etaState;

  @override
  Widget build(BuildContext context) {
    final progress = transfer.progress.clamp(0.0, 1.0);
    final muted = AppTokens.mutedTextFor(context);
    final strongText = transfer.phase == TransferUiPhase.failed
        ? AppTokens.dangerFor(context)
        : AppTokens.accentFor(context);
    final metrics = _buildTransferProgressMetrics(transfer, etaState);
    final indeterminate = progress == 0 &&
        (transfer.phase == TransferUiPhase.preparing ||
            transfer.phase == TransferUiPhase.waiting ||
            transfer.phase == TransferUiPhase.transferring);
    final queueLabel = transfer.phase == TransferUiPhase.waiting &&
            transfer.queuePosition != null &&
            transfer.queuePosition! > 0
        ? AppCopy.text('uiQueuePosition', ['${transfer.queuePosition}'])
        : '';
    final faceLabel =
        metrics.etaLabel.isNotEmpty ? metrics.etaLabel : queueLabel;
    final details = metrics.details;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        const SizedBox(height: AppTokens.space12),
        if (!indeterminate || faceLabel.isNotEmpty) ...[
          Row(
            children: [
              if (faceLabel.isNotEmpty)
                Flexible(
                  child: _MetricText(
                    faceLabel,
                    color: metrics.etaLabel.isNotEmpty ? strongText : muted,
                  ),
                ),
              const Spacer(),
              if (!indeterminate)
                _MetricText(
                  '${(progress * 100).clamp(0, 100).toInt()}%',
                  color: strongText,
                  fontWeight: FontWeight.w600,
                ),
              if (details.isNotEmpty) ...[
                const SizedBox(width: AppTokens.space4),
                ExcludeSemantics(
                  child: Icon(
                    showDetails
                        ? LucideIcons.chevron_up
                        : LucideIcons.chevron_down,
                    size: 16,
                    color: muted,
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: AppTokens.space4),
        ],
        _TransferBar(
          value: indeterminate ? null : progress,
          color: accentColor,
        ),
        _TransferDetailsReveal(
          details: showDetails ? details : const [],
          color: muted,
        ),
      ],
    );
  }
}

/// Bytes, speed and file count under the bar, opened and closed with a
/// short size animation. Empty [details] collapse it.
class _TransferDetailsReveal extends StatelessWidget {
  const _TransferDetailsReveal({required this.details, required this.color});

  final List<String> details;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AnimatedSize(
      duration: AppMotion.quick,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: details.isEmpty
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.only(top: AppTokens.space8),
              child: Wrap(
                spacing: AppTokens.space12,
                runSpacing: AppTokens.space4,
                children: [
                  for (final detail in details)
                    _MetricText(detail, color: color),
                ],
              ),
            ),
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
  });

  final String label;
  final Color color;
  final FontWeight fontWeight;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontFamily: AppTokens.fontFamily,
        fontSize: 12,
        fontWeight: fontWeight,
        color: color,
        fontFeatures: AppTokens.tabularNums,
      ),
    );
  }
}
