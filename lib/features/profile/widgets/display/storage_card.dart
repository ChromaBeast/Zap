import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_progress_bar.dart';
import 'package:zap/features/profile/widgets/sheets/data_storage_sheet.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

class StorageCard extends StatelessWidget {
  final int totalBytes;
  final int totalFiles;

  const StorageCard({
    super.key,
    required this.totalBytes,
    required this.totalFiles,
  });

  @override
  Widget build(BuildContext context) {
    // Mock device storage representation
    const double totalStorage = 128.0 * 1024.0 * 1024.0 * 1024.0; // 128 GB
    final double usedStorage = 64.0 * 1024.0 * 1024.0 * 1024.0 + totalBytes; // 64 GB + moved bytes
    final double progress = usedStorage / totalStorage;
    final double freeStorage = totalStorage - usedStorage;

    return ZapCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Device Storage',
                style: AppTextStyles.titleMedium.copyWith(
                  color: AppColors.getTextPrimary(context),
                ),
              ),
              GestureDetector(
                onTap: () => DataStorageSheet.show(),
                child: Text(
                  'Manage Files',
                  style: AppTextStyles.labelSmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          ZapProgressBar(value: progress),
          const SizedBox(height: AppSpacing.sm),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Used: ${FileSizeFormatter.format(usedStorage.toInt())}',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.getTextSecondary(context),
                ),
              ),
              Text(
                'Free: ${FileSizeFormatter.format(freeStorage.toInt())}',
                style: AppTextStyles.labelSmall.copyWith(
                  color: AppColors.getTextSecondary(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            'Zap moved ${FileSizeFormatter.format(totalBytes)} across $totalFiles transfers',
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.getTextSecondary(context),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
