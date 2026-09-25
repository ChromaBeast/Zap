part of 'transfer_progress_item.dart';

Widget? _buildTransferProgressFooter({
  required BuildContext context,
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
                isPrimary: true,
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
  final isDark = Theme.of(context).brightness == Brightness.dark;
  final primaryBg = accent ?? AppTokens.signalBlue;
  final secondaryBg = isDark ? AppTokens.raisedDark : AppTokens.raised;
  final secondaryBorder = isDark ? AppTokens.border : AppTokens.lightBorder;
  final secondaryFg = isDark ? AppTokens.inkPrimaryDk : AppTokens.inkPrimary;

  return TextButton(
    onPressed: onPressed,
    style: TextButton.styleFrom(
      foregroundColor: isPrimary ? Colors.white : secondaryFg,
      backgroundColor: isPrimary ? primaryBg : secondaryBg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      minimumSize: const Size(0, 42),
      elevation: isPrimary ? 0 : 0.5,
      shadowColor: Colors.black.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        side: isPrimary
            ? BorderSide.none
            : BorderSide(color: secondaryBorder, width: 1.0),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
    child: Text(
      label ?? '',
      style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
    ),
  );
}
