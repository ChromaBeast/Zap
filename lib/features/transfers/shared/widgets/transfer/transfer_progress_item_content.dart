part of 'transfer_progress_item.dart';

/// Card body for one transfer: header row, live metrics, then the footer.
/// A running card shows percent and time left; tapping it calls
/// [onToggleDetails] to reveal bytes, speed and file count.
class _TransferProgressContent extends StatelessWidget {
  const _TransferProgressContent({
    required this.transfer,
    required this.showDetails,
    this.onToggleDetails,
    this.etaState,
  });

  final ActiveTransfer transfer;
  final TransferEtaState? etaState;
  final bool showDetails;
  final VoidCallback? onToggleDetails;

  @override
  Widget build(BuildContext context) {
    final progress = transfer.progress;
    final status = transfer.status;
    final phase = transfer.phase;
    final action = transfer.action;
    final actionLabel = transfer.actionLabel;
    final hasAction = actionLabel != null && action != null;
    // Figma shows Cancel as a plain X in the card's corner, not a footer button.
    final cancelAsClose =
        hasAction && transfer.actionKind == TransferActionKind.cancel;
    final isTerminal =
        phase.isTerminal || TransferStringUtils.isTerminalStatus(status);
    final barColor =
        transfer.isDownload ? AppTokens.signalGreen : AppTokens.signalBlue;
    final footer = _TransferProgressFooter.forTransfer(
      transfer,
      showPrimaryAction: hasAction && !cancelAsClose,
    );

    final isQueuedStatus = status.toLowerCase().contains('queued');
    final badge = _transferBadgeStyle(
      context,
      phase: phase,
      isTerminal: isTerminal,
      accent: barColor,
      runningLabel: isQueuedStatus
          ? AppCopy.text('ui9e437c74')
          : progress >= 1.0 && phase == TransferUiPhase.transferring
              ? AppCopy.text('ui86e0e3ee')
              : phase.label,
    );

    final isQueued =
        phase == TransferUiPhase.waiting && progress == 0 && isQueuedStatus;
    final showMetrics = !isTerminal && !isQueued;
    // Running transfers show the bar and speed instead of a status chip.
    final showPill = isTerminal ||
        isQueued ||
        progress >= 1.0 ||
        phase != TransferUiPhase.transferring;
    final onToggle = showMetrics &&
            _buildTransferProgressMetrics(transfer, etaState).details.isNotEmpty
        ? onToggleDetails
        : null;

    return _TransferCardShell(
      label: '${transfer.fileName}, ${badge.label}',
      value: '${(progress.clamp(0.0, 1.0) * 100).floor()}%',
      showDetails: showDetails,
      onToggleDetails: onToggle,
      children: [
        _TransferProgressHeader(
          transfer: transfer,
          accentColor: badge.accent,
          pill: showPill ? badge : null,
          showClose: cancelAsClose,
        ),
        if (showMetrics)
          _TransferProgressItemMetrics(
            transfer: transfer,
            etaState: etaState,
            accentColor: badge.accent,
            showDetails: showDetails,
          ),
        if (footer.isVisible) ...[
          const SizedBox(height: AppTokens.space8),
          footer,
        ],
      ],
    );
  }
}

/// Card surface and semantics. With [onToggleDetails] the whole card is a
/// button that opens or closes the details; buttons inside it still win
/// their own taps.
class _TransferCardShell extends StatelessWidget {
  const _TransferCardShell({
    required this.label,
    required this.value,
    required this.showDetails,
    required this.onToggleDetails,
    required this.children,
  });

  final String label;
  final String value;
  final bool showDetails;
  final VoidCallback? onToggleDetails;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final onToggle = onToggleDetails;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );
    final fill = AppTokens.cardFor(context);
    final hoverFill = Color.alphaBlend(
        (AppTokens.isDark(context) ? Colors.white : Colors.black)
            .withValues(alpha: 0.04),
        fill);
    // Always wrapped, even with nothing to toggle: a finished transfer drops
    // its details toggle, and changing the tree's shape at that moment would
    // rebuild the card's state and skip the finish moment.
    return AppPressable(
      onTap: onToggle,
      builder: (context,
              {required hovered, required pressed, required focused}) =>
          Semantics(
        container: true,
        button: onToggle != null,
        hint: onToggle == null
            ? null
            : AppCopy.text(showDetails ? 'ui8aa23e3f' : 'uidc152062'),
        label: label,
        value: value,
        // Same press, hover and focus feedback as a tappable AppCard.
        child: AnimatedScale(
          scale: pressed ? 0.98 : 1,
          curve: AppMotion.spring,
          duration: M3EMotion.short3,
          child: AnimatedContainer(
            duration: M3EMotion.short4,
            curve: M3EMotion.standard,
            padding: const EdgeInsets.all(AppTokens.space16),
            decoration: BoxDecoration(
              color: hovered ? hoverFill : fill,
              borderRadius: BorderRadius.circular(AppTokens.r20),
              border: Border.all(
                color: focused ? AppTokens.signalBlue : Colors.transparent,
                width: focused ? 2 : 1,
              ),
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

/// File icon, name, optional status pill and subtitle, and the close button
/// that stands in for Cancel.
class _TransferProgressHeader extends StatelessWidget {
  const _TransferProgressHeader({
    required this.transfer,
    required this.accentColor,
    required this.pill,
    required this.showClose,
  });

  final ActiveTransfer transfer;
  final Color accentColor;
  final _TransferBadgeStyle? pill;
  final bool showClose;

  @override
  Widget build(BuildContext context) {
    final pill = this.pill;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _TransferProgressStatusIcon(
          fileName: transfer.fileName,
          accentColor: accentColor,
          completed: transfer.phase == TransferUiPhase.completed,
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                transfer.fileName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
              ),
              if (pill != null) ...[
                const SizedBox(height: AppTokens.space4),
                _TransferStatusPill(
                  label: pill.label,
                  foreground: pill.foreground,
                  background: pill.background,
                ),
              ],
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
        if (showClose)
          IconButton(
            onPressed: transfer.action,
            tooltip: transfer.actionLabel,
            icon: Icon(LucideIcons.x,
                size: 20, color: AppTokens.textFor(context)),
          ),
      ],
    );
  }
}

typedef _TransferBadgeStyle = ({
  String label,
  Color foreground,
  Color background,
  Color accent,
});

/// Pill colours/label and icon accent for one phase. Terminal phases have
/// fixed styling; a running row (or a terminal *status* string on a running
/// phase) uses the accent tint with [runningLabel].
_TransferBadgeStyle _transferBadgeStyle(
  BuildContext context, {
  required TransferUiPhase phase,
  required bool isTerminal,
  required Color accent,
  required String runningLabel,
}) {
  final muted = AppTokens.mutedTextFor(context);
  switch (phase) {
    case TransferUiPhase.completed:
      final success = AppTokens.successFor(context);
      return (
        label: AppCopy.text('ui8dd31791'),
        foreground: success,
        background: success.withValues(alpha: 0.14),
        accent: accent,
      );
    case TransferUiPhase.failed:
      final danger = AppTokens.dangerFor(context);
      return (
        label: AppCopy.text('ui5579c3d4'),
        foreground: danger,
        background: danger.withValues(alpha: 0.12),
        accent: danger,
      );
    case TransferUiPhase.cancelled:
      return (
        label: AppCopy.text('uia62b09bc'),
        foreground: muted,
        background: AppTokens.elevatedFor(context),
        accent: muted,
      );
    case TransferUiPhase.preparing:
    case TransferUiPhase.waiting:
    case TransferUiPhase.transferring:
    case TransferUiPhase.verifying:
      if (isTerminal) {
        // Terminal status text on a non-terminal phase: neutral styling.
        return (
          label: runningLabel,
          foreground: muted,
          background: AppTokens.elevatedFor(context),
          accent: accent,
        );
      }
      final tone = AppTokens.accentFor(context);
      return (
        label: runningLabel,
        foreground: tone,
        background: tone.withValues(alpha: 0.12),
        accent: accent,
      );
  }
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
    // The pill text changes only on a phase change or terminal state, never
    // per progress tick, so it is the one live region on the card.
    return Semantics(
      liveRegion: true,
      container: true,
      label: label,
      excludeSemantics: true,
      child: Container(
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
      ),
    );
  }
}
