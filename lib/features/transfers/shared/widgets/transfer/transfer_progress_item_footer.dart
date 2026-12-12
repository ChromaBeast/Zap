part of 'transfer_progress_item.dart';

typedef _TransferFooterAction = ({
  String label,
  VoidCallback onPressed,
  bool isPrimary,
});

/// Detail line and action buttons under a transfer card.
class _TransferProgressFooter extends StatelessWidget {
  const _TransferProgressFooter({
    required this.detail,
    required this.primary,
    required this.secondary,
    this.fileName = '',
  });

  /// Picks the transfer's own actions, or recovery actions where it set none:
  /// a failed row whose producer set no actions must still offer a way
  /// forward. [showPrimaryAction] is false when the primary action is shown
  /// elsewhere (Cancel as the card's close button).
  factory _TransferProgressFooter.forTransfer(
    ActiveTransfer transfer, {
    required bool showPrimaryAction,
  }) {
    final recovery = _deriveFallbackRecoveryAction(transfer);
    return _TransferProgressFooter(
      fileName: transfer.fileName,
      detail: _transferDetailFor(transfer),
      primary: showPrimaryAction
          ? (
              label: transfer.actionLabel!,
              onPressed: transfer.action!,
              isPrimary: transfer.actionKind != TransferActionKind.cancel,
            )
          : _footerAction(
              recovery.primaryLabel,
              recovery.primaryAction,
              isPrimary: true,
            ),
      secondary: _footerAction(
            transfer.secondaryActionLabel,
            transfer.secondaryAction,
            isPrimary: false,
          ) ??
          _footerAction(
            recovery.secondaryLabel,
            recovery.secondaryAction,
            isPrimary: false,
          ),
    );
  }

  final String fileName;
  final String? detail;
  final _TransferFooterAction? primary;
  final _TransferFooterAction? secondary;

  bool get _hasDetail {
    final detail = this.detail;
    return detail != null && detail.trim().isNotEmpty;
  }

  /// False when there is nothing to show, so the card adds no gap for it.
  bool get isVisible => _hasDetail || primary != null || secondary != null;

  static _TransferFooterAction? _footerAction(
    String? label,
    VoidCallback? onPressed, {
    required bool isPrimary,
  }) {
    if (label == null || onPressed == null) return null;
    return (label: label, onPressed: onPressed, isPrimary: isPrimary);
  }

  @override
  Widget build(BuildContext context) {
    final detail = this.detail;
    final actions = [secondary, primary].whereType<_TransferFooterAction>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        if (_hasDetail && detail != null)
          Text(
            AppCopy.translate(detail),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppTokens.mutedTextFor(context),
                  height: 1.25,
                  fontFeatures: AppTokens.tabularNums,
                ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        // Cancel is the common running-transfer action; keep it quiet so the
        // card's progress, not the button, leads (Figma shows a plain dismiss).
        if (actions.isNotEmpty) ...[
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final action in actions)
                // Several rows can show the same label; name the file so a
                // screen reader or hover says which transfer it acts on.
                Tooltip(
                  message: fileName.isEmpty
                      ? action.label
                      : '${action.label}: $fileName',
                  child: AppButton(
                    onTap: action.onPressed,
                    label: action.label,
                    semanticLabel:
                        fileName.isEmpty ? null : '${action.label}, $fileName',
                    size: AppButtonSize.small,
                    variant: action.isPrimary
                        ? AppButtonVariant.primary
                        : AppButtonVariant.secondary,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
