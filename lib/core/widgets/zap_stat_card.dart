import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class ZapStatCard extends StatelessWidget {
  final String value;
  final String label;

  const ZapStatCard({
    super.key,
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTextStyles.displayLarge.copyWith(
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Text(
          label,
          style: AppTextStyles.labelSmall.copyWith(
            color: AppColors.getTextSecondary(context),
          ),
        ),
      ],
    );
  }
}
