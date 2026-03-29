import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';

class TransferActionButtons extends StatelessWidget {
  final RemoteShareController controller;

  const TransferActionButtons({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withValues(alpha: 0.98),
        border: Border(
          top: BorderSide(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 16),
        child: Obx(() {
          final summary = summarizeSelectedFiles(controller.selectedFiles);
          final theme = Theme.of(context);

          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                summary.hasFiles
                    ? '${summary.countLabel} ready | ${summary.sizeLabel}'
                    : 'Pick files first, then choose a target.',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (summary.hasInvalidFiles) ...[
                const SizedBox(height: 6),
                Text(
                  'Some selected files need attention before sending.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: ElevatedButton.icon(
                        onPressed: () => controller.showSendTargetPicker(
                          pickIfEmpty: false,
                          allowChangeFiles: false,
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        icon:
                            const Icon(Icons.send_rounded, color: Colors.white),
                        label: const Text(
                          'Choose Target',
                          style: TextStyle(fontSize: 16, color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    height: 56,
                    width: 56,
                    child: ElevatedButton(
                      onPressed: () => Get.toNamed(AppRoutes.scanQr),
                      style: ElevatedButton.styleFrom(
                        backgroundColor:
                            AppTheme.primaryColor.withValues(alpha: 0.1),
                        foregroundColor: AppTheme.primaryColor,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 0,
                      ),
                      child: const Icon(Icons.qr_code_scanner_rounded),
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
