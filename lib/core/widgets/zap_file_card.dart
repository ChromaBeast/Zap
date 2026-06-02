import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class ZapFileCard extends StatelessWidget {
  final String name;
  final String size;
  final Widget? thumbnail;
  final VoidCallback? onRemove;

  const ZapFileCard({
    super.key,
    required this.name,
    required this.size,
    this.thumbnail,
    this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurfaceAlt : AppColors.surfaceAlt;
    final textPrimary = AppColors.getTextPrimary(context);
    final textSecondary = AppColors.getTextSecondary(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Row(
        children: [
          // File Icon or Thumbnail
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.radiusSm),
            ),
            child: thumbnail ??
                const Icon(
                  LucideIcons.file,
                  color: AppColors.primary,
                  size: 20,
                ),
          ),
          const SizedBox(width: AppSpacing.sm),
          // File Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.titleMedium.copyWith(
                    fontSize: 13,
                    color: textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  size,
                  style: AppTextStyles.labelSmall.copyWith(
                    color: textSecondary,
                  ),
                ),
              ],
            ),
          ),
          // Remove Button
          if (onRemove != null) ...[
            const SizedBox(width: AppSpacing.sm),
            IconButton(
              icon: const Icon(LucideIcons.x, size: 16),
              onPressed: onRemove,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              visualDensity: VisualDensity.compact,
              color: textSecondary,
            ),
          ],
        ],
      ),
    );
  }
}
