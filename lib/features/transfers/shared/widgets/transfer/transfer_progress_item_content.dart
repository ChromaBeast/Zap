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
  // Figma shows Cancel as a plain X in the card's corner, not a footer button.
  final cancelAsClose = hasAction &&
      (transfer.actionLabel ?? '').toLowerCase().startsWith('cancel');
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
    hasAction: hasAction && !cancelAsClose,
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
      ? AppTokens.dangerFor(context)
      : phase == TransferUiPhase.cancelled
          ? AppTokens.mutedTextFor(context)
          : barColor;

  final failedLike =
      phase == TransferUiPhase.failed || phase == TransferUiPhase.cancelled;
  final badgeFg = isTerminal
      ? (phase == TransferUiPhase.completed
          ? AppTokens.successFor(context)
          : failedLike && phase == TransferUiPhase.failed
              ? AppTokens.dangerFor(context)
              : AppTokens.mutedTextFor(context))
      : AppTokens.accentFor(context);
  final badgeBg = isTerminal
      ? (phase == TransferUiPhase.completed
          ? AppTokens.successFor(context).withValues(alpha: 0.14)
          : phase == TransferUiPhase.failed
              ? AppTokens.dangerFor(context).withValues(alpha: 0.12)
              : AppTokens.elevatedFor(context))
      : AppTokens.accentFor(context).withValues(alpha: 0.12);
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

  final isQueued = phase == TransferUiPhase.waiting &&
      progress == 0 &&
      status.toLowerCase().contains('queued');
  final showMetrics = !isTerminal && !isQueued;
  // Running transfers show the bar and speed instead of a status chip.
  final showPill = isTerminal ||
      isQueued ||
      progress >= 1.0 ||
      phase != TransferUiPhase.transferring;

  return Container(
    padding: const EdgeInsets.all(AppTokens.space16),
    decoration: BoxDecoration(
      color: AppTokens.cardFor(context),
      borderRadius: BorderRadius.circular(AppTokens.r20),
      border: Border.all(color: AppTokens.subtleBorderFor(context)),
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
              size: 48.0,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        transfer.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTokens.titleMd.copyWith(
                          color: AppTokens.textFor(context),
                        ),
                      ),
                      if (showPill) ...[
                        const SizedBox(height: AppTokens.space4),
                        _TransferStatusPill(
                          label: badgeLabel,
                          foreground: badgeFg,
                          background: badgeBg,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _buildTransferSubtitle(transfer),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontFeatures: AppTokens.tabularNums,
                    ),
                  ),
                ],
              ),
            ),
            if (cancelAsClose)
              IconButton(
                onPressed: transfer.action,
                tooltip: transfer.actionLabel,
                icon: Icon(LucideIcons.x,
                    size: 20, color: AppTokens.textFor(context)),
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

/// Status pill: dot + 12/500 label on a tone tint.
class _TransferStatusPill extends StatelessWidget {
  const _TransferStatusPill({
    required this.label,
    required this.foreground,
    required this.background,
  });

  final String label;
  final Color foreground;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppTokens.rFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration:
                BoxDecoration(color: foreground, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTokens.fontFamily,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: foreground,
              fontFeatures: AppTokens.tabularNums,
            ),
          ),
        ],
      ),
    );
  }
}
