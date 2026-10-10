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
  final barColor =
      transfer.isDownload ? AppTheme.accentTeal : AppTheme.primaryColor;
  final recovery = _deriveFallbackRecoveryAction(transfer);
  final footer = _buildTransferProgressFooter(
    context: context,
    theme: Theme.of(context),
    detail: transfer.detail,
    tertiaryText: AppTokens.tertiaryTextFor(context),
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
      ? AppTokens.signalRose
      : phase == TransferUiPhase.cancelled
          ? AppTokens.mutedTextFor(context)
          : barColor;

  final badgeBg = isTerminal
      ? (phase == TransferUiPhase.completed
          ? AppTokens.successTint
          : cs.errorContainer)
      : cs.primaryContainer;
  final badgeFg = isTerminal
      ? (phase == TransferUiPhase.completed
          ? AppTokens.successStrong
          : cs.error)
      : cs.primary;
  final badgeLabel = phase == TransferUiPhase.completed
      ? AppCopy.text('ui8dd31791')
      : phase == TransferUiPhase.failed
          ? AppCopy.text('ui5579c3d4')
          : phase == TransferUiPhase.cancelled
              ? AppCopy.text('uia62b09bc')
              : status.toLowerCase().contains('queued')
                  ? AppCopy.text('ui9e437c74')
                  : progress >= 1.0 && phase == TransferUiPhase.transferring
                      ? AppCopy.text('ui86e0e3ee')
                      : phase.label;

  final isDark = Theme.of(context).brightness == Brightness.dark;
  final cardBg = isDark
      ? AppTokens.surfaceDark.withValues(alpha: 0.65)
      : AppTokens.surface.withValues(alpha: 0.85);

  final showMetrics = !isTerminal;

  return Container(
    padding: const EdgeInsets.all(AppTokens.space16),
    decoration: BoxDecoration(
      color: cardBg,
      borderRadius: BorderRadius.circular(AppTokens.r16),
      border: Border.all(
        color: accentColor.withValues(alpha: 0.22),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: accentColor.withValues(alpha: 0.08),
          blurRadius: 16,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _TransferProgressItemIcon(
              fileName: transfer.fileName,
              accentColor: accentColor,
              size: 44.0,
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          transfer.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: cs.onSurface,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: badgeBg,
                          borderRadius: BorderRadius.circular(AppTokens.r20),
                        ),
                        child: Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: badgeFg,
                            fontFeatures: AppTokens.tabularNums,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _buildTransferSubtitle(transfer),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: cs.onSurfaceVariant,
                      fontFeatures: AppTokens.tabularNums,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (showMetrics)
          _TransferProgressItemMetrics(
            transfer: transfer,
            accentColor: accentColor,
            colorScheme: cs,
          ),
        if (footer != null) ...[
          const SizedBox(height: AppTokens.space8),
          footer,
        ],
      ],
    ),
  );
}
