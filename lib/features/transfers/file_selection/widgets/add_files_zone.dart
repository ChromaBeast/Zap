import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class AddFilesZone extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const AddFilesZone({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final hasFiles = controller.selectedFiles.isNotEmpty;

      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
        child: ZapCard(
          onTap: () => controller.pickFiles(type: FileType.any),
          padding: EdgeInsets.zero,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            height: hasFiles ? 80 : 160,
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.radiusMd),
            ),
            child: hasFiles
                ? Row(
                    children: [
                      const Icon(LucideIcons.uploadCloud, color: AppColors.primary, size: 24),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Text(
                          'Add more files or folders',
                          style: AppTextStyles.titleMedium.copyWith(color: AppColors.primary),
                        ),
                      ),
                      const Icon(LucideIcons.plus, color: AppColors.primary, size: 20),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(LucideIcons.uploadCloud, color: AppColors.primary, size: 36),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        'Tap to add files',
                        style: AppTextStyles.titleMedium.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        'Supports files, folders, and archives',
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: AppColors.getTextSecondary(context),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      );
    });
  }
}
