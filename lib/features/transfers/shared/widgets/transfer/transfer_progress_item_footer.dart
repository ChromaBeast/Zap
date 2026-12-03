part of 'transfer_progress_item.dart';

Widget? _buildTransferProgressFooter({
  required BuildContext context,
  required ThemeData theme,
  required String? detail,
  required Color tertiaryText,
  required bool hasAction,
  required VoidCallback? action,
  required String? actionLabel,
  required TransferActionKind? actionKind,
  required bool hasSecondaryAction,
  required VoidCallback? secondaryAction,
  required String? secondaryActionLabel,
  required Color accent,
  String? fallbackActionLabel,
  VoidCallback? fallbackAction,
  String? fallbackSecondaryActionLabel,
  VoidCallback? fallbackSecondaryAction,
}) {
  final hasDetail = detail != null && detail.trim().isNotEmpty;
  final hasFallbackAction =
      fallbackActionLabel != null && fallbackAction != null;
  final hasFallbackSecondaryAction =
      fallbackSecondaryActionLabel != null && fallbackSecondaryAction != null;
  if (!hasDetail &&
      !hasAction &&
      !hasSecondaryAction &&
      !hasFallbackAction &&
      !hasFallbackSecondaryAction) {
    return null;
  }

  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 12),
      if (hasDetail)
        Text(
          AppCopy.translate(detail),
          style: theme.textTheme.bodySmall?.copyWith(
            color: tertiaryText,
            height: 1.25,
            fontFeatures: AppTokens.tabularNums,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      // Cancel is the common running-transfer action; keep it quiet so the
      // card's progress, not the button, leads (Figma shows a plain dismiss).
      // Fallback recovery buttons count too: a failed row whose producer set
      // no actions must still offer a way forward.
      if (hasAction ||
          hasSecondaryAction ||
          hasFallbackAction ||
          hasFallbackSecondaryAction) ...[
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (hasSecondaryAction)
              _transferProgressActionButton(
                context: context,
                onPressed: secondaryAction,
                label: secondaryActionLabel,
                isPrimary: false,
              ),
            if (!hasSecondaryAction && hasFallbackSecondaryAction)
              _transferProgressActionButton(
                context: context,
                onPressed: fallbackSecondaryAction,
                label: fallbackSecondaryActionLabel,
                isPrimary: false,
              ),
            if (hasAction)
              _transferProgressActionButton(
                context: context,
                onPressed: action,
                label: actionLabel,
                isPrimary: actionKind != TransferActionKind.cancel,
                accent: accent,
              ),
            if (!hasAction && hasFallbackAction)
              _transferProgressActionButton(
                context: context,
                onPressed: fallbackAction,
                label: fallbackActionLabel,
                isPrimary: true,
                accent: accent,
              ),
          ],
        ),
      ],
    ],
  );
}

Widget _transferProgressActionButton({
  required BuildContext context,
  required VoidCallback? onPressed,
  required String? label,
  required bool isPrimary,
  Color? accent,
}) {
  return AppButton(
    onTap: onPressed,
    label: label ?? '',
    size: AppButtonSize.small,
    variant:
        isPrimary ? AppButtonVariant.primary : AppButtonVariant.secondary,
  );
}
