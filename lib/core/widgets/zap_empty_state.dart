import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_button.dart';

class ZapEmptyState extends StatelessWidget {
  final Widget? icon;
  final IconData? iconData;
  final String headline;
  final String subtext;
  final String? actionLabel;
  final VoidCallback? onAction;

  const ZapEmptyState({
    super.key,
    this.icon,
    this.iconData,
    required this.headline,
    required this.subtext,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    Widget? iconWidget = icon;
    if (iconWidget == null && iconData != null) {
      iconWidget = Container(
        padding: const EdgeInsets.all(AppSpacing.lg),
        decoration: BoxDecoration(
          color: AppColors.primaryLight,
          shape: BoxShape.circle,
        ),
        child: Icon(
          iconData,
          size: 48,
          color: AppColors.primary,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl,
        vertical: AppSpacing.xxl,
      ),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            if (iconWidget != null) ...[
              iconWidget,
              const SizedBox(height: AppSpacing.lg),
            ],
            Text(
              headline,
              style: AppTextStyles.titleMedium.copyWith(
                color: AppColors.getTextPrimary(context),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtext,
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.getTextSecondary(context),
              ),
              textAlign: TextAlign.center,
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppSpacing.xl),
              ZapButton(
                label: actionLabel!,
                onTap: onAction,
                variant: ZapButtonVariant.primary,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
