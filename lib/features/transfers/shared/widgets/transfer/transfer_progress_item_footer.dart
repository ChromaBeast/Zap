part of 'transfer_progress_item.dart';

Widget? _buildTransferProgressFooter({
  required ThemeData theme,
  required String? detail,
  required Color tertiaryText,
  required bool hasAction,
  required VoidCallback? action,
  required String? actionLabel,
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
          detail,
          style: theme.textTheme.bodySmall?.copyWith(
            color: tertiaryText,
            height: 1.25,
            fontFeatures: AppTokens.tabularNums,
          ),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      if (hasAction || hasSecondaryAction) ...[
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            if (hasSecondaryAction)
              _transferProgressActionButton(
                onPressed: secondaryAction,
                label: secondaryActionLabel,
                isPrimary: false,
              ),
            if (!hasSecondaryAction && hasFallbackSecondaryAction)
              _transferProgressActionButton(
                onPressed: fallbackSecondaryAction,
                label: fallbackSecondaryActionLabel,
                isPrimary: false,
              ),
            if (hasAction)
              _transferProgressActionButton(
                onPressed: action,
                label: actionLabel,
                isPrimary: true,
                accent: accent,
              ),
            if (!hasAction && hasFallbackAction)
              _transferProgressActionButton(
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
  required VoidCallback? onPressed,
  required String? label,
  required bool isPrimary,
  Color? accent,
}) {
  return TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: isPrimary ? Colors.white : null,
      backgroundColor: isPrimary ? accent : null,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      minimumSize: const Size(0, 44),
      shape: RoundedRectangleBorder(
        side: isPrimary || accent == null
            ? BorderSide.none
            : BorderSide(color: accent.withValues(alpha: 0.18)),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    child: Text(label ?? ''),
  );
}
