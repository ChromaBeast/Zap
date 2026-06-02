import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

enum ZapButtonVariant { primary, secondary, ghost, destructive }

class ZapButton extends StatelessWidget {
  final String label;
  final ZapButtonVariant variant;
  final bool isLoading;
  final VoidCallback? onTap;
  final bool fullWidth;
  final bool compact;
  final IconData? icon;

  const ZapButton({
    super.key,
    required this.label,
    this.variant = ZapButtonVariant.primary,
    this.isLoading = false,
    this.onTap,
    this.fullWidth = false,
    this.compact = false,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final theme = Theme.of(context);
    final isEnabled = onTap != null && !isLoading;

    Color bg;
    Color fg;
    final border = BorderSide.none;

    switch (variant) {
      case ZapButtonVariant.primary:
        bg = isEnabled ? theme.primaryColor : theme.primaryColor.withValues(alpha: 0.5);
        fg = Colors.white;
        break;
      case ZapButtonVariant.secondary:
        bg = isEnabled
            ? (isDark ? AppColors.darkSurfaceAlt : AppColors.primaryLight)
            : (isDark ? AppColors.darkSurfaceAlt.withValues(alpha: 0.5) : AppColors.primaryLight.withValues(alpha: 0.5));
        fg = isEnabled ? theme.primaryColor : theme.primaryColor.withValues(alpha: 0.5);
        break;
      case ZapButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isEnabled
            ? (isDark ? AppColors.darkTextPrimary : AppColors.textPrimary)
            : (isDark ? AppColors.darkTextDisabled : AppColors.textDisabled);
        break;
      case ZapButtonVariant.destructive:
        bg = isEnabled ? AppColors.error : AppColors.error.withValues(alpha: 0.5);
        fg = Colors.white;
        break;
    }

    final verticalPadding = compact ? AppSpacing.sm : AppSpacing.md;
    final horizontalPadding = compact ? AppSpacing.md : AppSpacing.lg;

    final Widget content = AnimatedSwitcher(
      duration: const Duration(milliseconds: 150),
      child: isLoading
          ? SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2.0,
                valueColor: AlwaysStoppedAnimation<Color>(fg),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: compact ? 16 : 18, color: fg),
                  const SizedBox(width: AppSpacing.sm),
                ],
                Text(
                  label,
                  style: AppTextStyles.labelLarge.copyWith(
                    color: fg,
                    fontSize: compact ? 12 : 14,
                  ),
                ),
              ],
            ),
    );

    final buttonStyle = TextButton.styleFrom(
      backgroundColor: bg,
      padding: EdgeInsets.symmetric(
        vertical: verticalPadding,
        horizontal: horizontalPadding,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.radiusFull),
        side: border,
      ),
    );

    Widget result = TextButton(
      onPressed: isEnabled ? onTap : null,
      style: buttonStyle,
      child: content,
    );

    if (fullWidth) {
      result = SizedBox(
        width: double.infinity,
        child: result,
      );
    }

    return result;
  }
}
