part of 'transfer_progress_item.dart';

Widget _buildTransferProgressContent({
  required BuildContext context,
  required ActiveTransfer transfer,
}) {
  final cs = Theme.of(context).colorScheme;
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
  final progressPercent = (progress * 100).clamp(0, 100).toInt();
  final progressLabel = progress >= 1.0
      ? 'Done'
      : showIndeterminate
          ? 'Live'
          : '$progressPercent%';
  final recovery = _deriveFallbackRecoveryAction(transfer);
  final footer = _buildTransferProgressFooter(
    theme: Theme.of(context),
    detail: transfer.detail,
    tertiaryText: ZapTokens.tertiaryTextFor(context),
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

  final accentColor = phase == TransferUiPhase.failed
      ? ZapTokens.signalRose
      : phase == TransferUiPhase.cancelled
          ? ZapTokens.mutedTextFor(context)
          : barColor;

  final badgeBg = isTerminal
      ? (phase == TransferUiPhase.completed
          ? const Color(0xFFDCFCE7)
          : cs.errorContainer)
      : cs.primaryContainer;
  final badgeFg = isTerminal
      ? (phase == TransferUiPhase.completed
          ? const Color(0xFF16A34A)
          : cs.error)
      : cs.primary;
  final badgeLabel = phase == TransferUiPhase.completed
      ? 'Done'
      : phase == TransferUiPhase.failed
          ? 'Failed'
          : phase == TransferUiPhase.cancelled
              ? 'Cancelled'
              : progressLabel;

  return ZapCard(
    color: cs.surfaceContainerLow,
    borderColor: cs.outlineVariant.withValues(alpha: 0.5),
    borderRadius: 10,
    margin: const EdgeInsets.only(bottom: 6),
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(7),
              ),
              alignment: Alignment.center,
              child: ZapFileGlyph(
                mimeType: transfer.fileName.contains('.')
                    ? 'image/${transfer.fileName.split('.').last}'
                    : null,
                size: 14,
                glow: false,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          transfer.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: badgeFg,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _buildTransferSubtitle(transfer),
                    style: TextStyle(
                      fontSize: 11,
                      color: cs.onSurfaceVariant,
                    ),
                  ),
                  if (!isTerminal && progress > 0) ...[
                    const SizedBox(height: 5),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(1),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 2,
                        backgroundColor: cs.outlineVariant,
                        valueColor: AlwaysStoppedAnimation<Color>(cs.primary),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (footer != null) ...[
          const SizedBox(height: 8),
          footer,
        ],
      ],
    ),
  );
}
