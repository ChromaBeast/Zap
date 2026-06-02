import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/file_selection/widgets/scheduled_queue_sheet.dart';
import 'package:zap/features/transfers/file_selection/widgets/scheduled_send_sheet.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class TransferActionButtons extends StatelessWidget {
  final RemoteShareWorkflow controller;

  const TransferActionButtons({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? AppColors.darkSurface : Colors.white;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.border,
            width: 0.5,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: AppSignalBuilder(() {
          final summary = summarizeSelectedFiles(controller.selectedFiles);
          final canSend = summary.canSend;
          
          final primaryLabel = !summary.hasFiles
              ? 'Add Files'
              : summary.hasInvalidFiles
                  ? 'Remove Invalid Files'
                  : 'Choose Target';

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                summary.hasFiles
                    ? '${summary.countLabel} ready | ${summary.sizeLabel}'
                    : 'Pick files first, then choose a target.',
                style: AppTextStyles.titleMedium,
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: ZapButton(
                      label: primaryLabel,
                      variant: ZapButtonVariant.primary,
                      onTap: !summary.hasFiles
                          ? () => controller.pickFilesForSend(
                                replaceSelection: true,
                                allowRecentSuggestions: false,
                              )
                          : summary.hasInvalidFiles
                              ? () => controller.selectedFiles.removeWhere(isInvalidSelectionFile)
                              : () => controller.showSendTargetPicker(
                                    pickIfEmpty: false,
                                    allowChangeFiles: false,
                                  ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  IconButton(
                    icon: const Icon(LucideIcons.qrCode),
                    onPressed: canSend ? () => Zap.toNamed(AppRoutes.scanQr) : null,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primaryLight,
                      foregroundColor: AppColors.primary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: ZapButton(
                      label: 'Send Later',
                      variant: ZapButtonVariant.ghost,
                      compact: true,
                      onTap: canSend ? () => showScheduledSendSheet(context, controller) : null,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ZapButton(
                      label: 'Queue',
                      variant: ZapButtonVariant.ghost,
                      compact: true,
                      onTap: () => showScheduledQueueSheet(context),
                    ),
                  ),
                ],
              ),
            ],
          );
        }),
      ),
    );
  }
}
