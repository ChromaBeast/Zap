import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : AppColors.primaryLight;

    return AppSignalBuilder(() {
      final analytics = controller.analytics;
      final totalFiles = analytics.total;
      final totalVolume = FileSizeFormatter.format(analytics.totalBytes);

      return Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(AppRadius.radiusLg),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transfer Stats',
                  style: AppTextStyles.titleMedium.copyWith(
                    color: AppColors.getTextPrimary(context),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 20),
                      color: AppColors.error,
                      onPressed: () {
                        controller.clearHistory();
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            // 3-Column stats row
            Row(
              children: [
                Expanded(
                  child: _ZapStatChip(
                    value: '$totalFiles',
                    label: 'Transfers',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _ZapStatChip(
                    value: '${analytics.sentCount}',
                    label: 'Sent',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _ZapStatChip(
                    value: totalVolume,
                    label: 'Volume',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _ZapStatChip extends StatelessWidget {
  final String value;
  final String label;

  const _ZapStatChip({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurfaceAlt : Colors.white;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm, horizontal: AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.radiusMd),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : AppColors.border,
        ),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: AppTextStyles.titleLarge.copyWith(color: AppColors.primary, fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: AppTextStyles.labelSmall.copyWith(color: AppColors.getTextSecondary(context)),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
