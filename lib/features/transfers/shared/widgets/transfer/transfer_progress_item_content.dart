part of 'transfer_progress_item.dart';

Widget _buildTransferProgressContent({
  required BuildContext context,
  required ActiveTransfer transfer,
}) {
  final theme = Theme.of(context);
  final scheme = theme.colorScheme;
  final progress = transfer.progress;
  final status = transfer.status;
  final phase = transfer.phase;
  final hasAction = transfer.actionLabel != null && transfer.action != null;
  final hasSecondaryAction =
      transfer.secondaryActionLabel != null && transfer.secondaryAction != null;
  final isTerminal =
      phase.isTerminal || TransferStringUtils.isTerminalStatus(status);
  final showIndeterminate = progress <= 0.0 &&
      !isTerminal &&
      (phase == TransferUiPhase.preparing ||
          phase == TransferUiPhase.waiting ||
          phase == TransferUiPhase.transferring ||
          status.toLowerCase().contains('notifying') ||
          status.toLowerCase().contains('queued'));

  final barColor =
      transfer.isDownload ? AppTheme.accentTeal : AppTheme.primaryColor;
  final secondaryText = scheme.onSurface.withValues(alpha: 0.66);
  final tertiaryText = scheme.onSurface.withValues(alpha: 0.46);
  final subtleSurface = scheme.surfaceContainerHighest.withValues(alpha: 0.32);
  final icon = transfer.isDownload
      ? Icons.file_download_rounded
      : Icons.file_upload_rounded;
  final progressPercent = (progress * 100).clamp(0, 100).toInt();
  final progressLabel = progress >= 1.0
      ? 'Done'
      : showIndeterminate
          ? 'Live'
          : '$progressPercent%';
  final statusLabel = _buildTransferStatusLabel(transfer);
  final liveMetricLabel = _buildTransferLiveMetricLabel(transfer);
  final trustLabel = _buildTransferTrustLabel(transfer);
  final etaConfidenceLabel = _buildEtaConfidenceLabel(transfer);
  final recovery = _deriveFallbackRecoveryAction(transfer);
  final footer = _buildTransferProgressFooter(
    theme: theme,
    detail: transfer.detail,
    tertiaryText: tertiaryText,
    hasAction: hasAction,
    action: transfer.action,
    actionLabel: transfer.actionLabel,
    hasSecondaryAction: hasSecondaryAction,
    secondaryAction: transfer.secondaryAction,
    secondaryActionLabel: transfer.secondaryActionLabel,
    accent: barColor,
    fallbackActionLabel: recovery.primaryLabel,
    fallbackAction: recovery.primaryAction,
    fallbackSecondaryActionLabel: recovery.secondaryLabel,
    fallbackSecondaryAction: recovery.secondaryAction,
  );

  return AppCard(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            _buildTransferPill(
              theme: theme,
              label: transfer.isDownload ? 'Receiving' : 'Sending',
              color: barColor,
              backgroundColor: barColor.withValues(alpha: 0.1),
            ),
            const Spacer(),
            _buildTransferPill(
              theme: theme,
              label: trustLabel,
              color: tertiaryText,
              backgroundColor: scheme.surfaceContainerHighest,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: subtleSurface,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: barColor, size: 18),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transfer.fileName,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    liveMetricLabel ?? statusLabel,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: secondaryText,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            _buildTransferPill(
              theme: theme,
              label: etaConfidenceLabel == null
                  ? progressLabel
                  : '$progressLabel | ETA $etaConfidenceLabel',
              color: barColor,
              backgroundColor: barColor.withValues(alpha: 0.1),
              textStyle: theme.textTheme.labelMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: showIndeterminate ? null : progress,
            backgroundColor: subtleSurface,
            valueColor: AlwaysStoppedAnimation<Color>(barColor),
            minHeight: 6,
          ),
        ),
        if (footer != null) footer,
      ],
    ),
  );
}

String _buildTransferStatusLabel(ActiveTransfer transfer) {
  final baseStatus = '${transfer.phase.label} - ${transfer.phase.nextStepHint}';
  final supplementalStatus = <String>[
    if (transfer.status.trim().isNotEmpty &&
        transfer.status.trim().toLowerCase() !=
            transfer.phase.label.toLowerCase())
      transfer.status.trim(),
    if ((transfer.targetLabel ?? '').isNotEmpty) transfer.targetLabel!,
    if (transfer.batchCount != null && transfer.batchCount! > 1)
      'Item ${transfer.batchIndex ?? 1} of ${transfer.batchCount}',
    if (transfer.queuePosition != null && transfer.queuePosition! > 0)
      'Queue position ${transfer.queuePosition}',
    if (transfer.etaRemaining != null && !transfer.etaRemaining!.isNegative)
      _formatTransferEta(transfer.etaRemaining!),
  ].join('  |  ');

  if (supplementalStatus.isEmpty) {
    return baseStatus;
  }
  return '$baseStatus  |  $supplementalStatus';
}

String? _buildTransferLiveMetricLabel(ActiveTransfer transfer) {
  final speed = transfer.currentSpeedBps ?? transfer.averageSpeedBps;
  if (speed == null || speed <= 0) return null;
  final direction = transfer.isDownload ? '↓' : '↑';
  final parts = <String>[
    '$direction ${TransferProgressFormatting.speed(speed)}',
    if (transfer.rttMs != null) 'RTT ${transfer.rttMs} ms',
    if (transfer.etaRemaining != null && !transfer.etaRemaining!.isNegative)
      TransferProgressFormatting.eta(transfer.etaRemaining!.inSeconds),
  ];
  return parts.join('  •  ');
}

Widget _buildTransferPill({
  required ThemeData theme,
  required String label,
  required Color color,
  required Color backgroundColor,
  TextStyle? textStyle,
}) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(
      color: backgroundColor,
      borderRadius: BorderRadius.circular(999),
    ),
    child: Text(
      label,
      style: (textStyle ?? theme.textTheme.labelSmall)?.copyWith(
        color: color,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}
