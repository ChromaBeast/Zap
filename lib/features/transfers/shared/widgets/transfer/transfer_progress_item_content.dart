part of 'transfer_progress_item.dart';

Widget _buildTransferProgressContent({
  required BuildContext context,
  required ActiveTransfer transfer,
}) {
  final theme = Theme.of(context);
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
  final trustLabel = _buildTransferTrustLabel(transfer);
  final recovery = _deriveFallbackRecoveryAction(transfer);
  final footer = _buildTransferProgressFooter(
    theme: theme,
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

  return ZapCard(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            ZapFileGlyph(
              mimeType: transfer.fileName.contains('.')
                  ? 'image/${transfer.fileName.split('.').last}'
                  : null,
              size: 40,
              glow: !isTerminal,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transfer.fileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZapTokens.titleLg.copyWith(
                      color: ZapTokens.textFor(context),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    phase == TransferUiPhase.completed
                        ? 'Completed'
                        : phase == TransferUiPhase.failed
                            ? 'Failed'
                            : phase == TransferUiPhase.cancelled
                                ? 'Cancelled'
                                : _buildTransferSubtitle(transfer),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.mutedTextFor(context),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (phase == TransferUiPhase.completed)
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZapTokens.signalGreen.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.check,
                  color: ZapTokens.signalGreen,
                  size: 18,
                ),
              )
            else if (phase == TransferUiPhase.failed)
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZapTokens.signalRose.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.circle_alert,
                  color: ZapTokens.signalRose,
                  size: 18,
                ),
              )
            else if (phase == TransferUiPhase.cancelled)
              Container(
                width: 32,
                height: 32,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ZapTokens.borderFor(context).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  LucideIcons.x,
                  color: ZapTokens.mutedTextFor(context),
                  size: 16,
                ),
              )
            else
              ZapProgressRing(
                value: progress,
                size: 32,
                color: accentColor,
                child: Text(
                  showIndeterminate ? '...' : '$progressPercent',
                  style: ZapTokens.label.copyWith(
                    fontSize: 9,
                    color: ZapTokens.textFor(context),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        ZapProgressBar(
          value: progress,
          color: accentColor,
          height: 6,
          animate: !isTerminal,
        ),
        const SizedBox(height: 10),
        _TransferMetricsGrid(
          transfer: transfer,
          progressLabel: progressLabel,
          trustLabel: trustLabel,
          routeLabel: _buildTransferRouteLabel(transfer),
          color: accentColor,
        ),
        if (footer != null) footer,
      ],
    ),
  );
}
