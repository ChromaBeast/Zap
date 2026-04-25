import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_controller.dart';
import 'package:zap/features/transfers/file_selection/widgets/file_selection_composer_summary.dart';
import 'package:zap/features/transfers/shared/services/targets/send_schedule_preset_service.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';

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
          final canSend = summary.canSend;
          final primaryLabel = !summary.hasFiles
              ? 'Add Files'
              : summary.hasInvalidFiles
                  ? 'Remove Invalid Files'
                  : 'Choose Target';
          final primaryIcon = !summary.hasFiles
              ? Icons.add_rounded
              : summary.hasInvalidFiles
                  ? Icons.cleaning_services_rounded
                  : Icons.send_rounded;
          final helperText = !summary.hasFiles
              ? 'Add at least one file before choosing a target.'
              : summary.hasInvalidFiles
                  ? 'Remove invalid files to continue.'
                  : 'Files are ready to send.';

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
                        onPressed: !summary.hasFiles
                            ? () => controller.pickFilesForSend(
                                  replaceSelection: true,
                                  allowRecentSuggestions: false,
                                )
                            : summary.hasInvalidFiles
                                ? () => controller.selectedFiles
                                    .removeWhere(isInvalidSelectionFile)
                                : () => controller.showSendTargetPicker(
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
                        icon: Icon(primaryIcon, color: Colors.white),
                        label: Text(
                          primaryLabel,
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Tooltip(
                    message: canSend
                        ? 'Scan a QR code'
                        : 'Add valid files before scanning a QR code',
                    child: SizedBox(
                      height: 56,
                      width: 56,
                      child: ElevatedButton(
                        onPressed: canSend
                            ? () => Get.toNamed(AppRoutes.scanQr)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.1),
                          foregroundColor: AppTheme.primaryColor,
                          disabledBackgroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.08),
                          disabledForegroundColor:
                              AppTheme.primaryColor.withValues(alpha: 0.28),
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                        ),
                        child: const Icon(Icons.qr_code_scanner_rounded),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: canSend
                          ? () => _scheduleSend(context, controller)
                          : null,
                      icon: const Icon(Icons.schedule_send_rounded),
                      label: const Text('Send Later'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _showScheduledQueue(context),
                      icon: const Icon(Icons.list_alt_rounded),
                      label: const Text('Queue'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                helperText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.68),
                  height: 1.35,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }

  void _scheduleSend(BuildContext context, RemoteShareController controller) {
    if (!Get.isRegistered<SendSchedulePresetService>()) {
      AppToast.error('Scheduling unavailable');
      return;
    }
    final service = Get.find<SendSchedulePresetService>();
    final now = DateTime.now();
    final runAt = now.add(const Duration(minutes: 10));
    service.addScheduled(
      label: 'Scheduled send',
      runAt: runAt,
      targetUserId: '',
      fileCount: controller.selectedFiles.length,
    );
    AppToast.success(
        'Queued for ${runAt.hour}:${runAt.minute.toString().padLeft(2, '0')}');
  }

  void _showScheduledQueue(BuildContext context) {
    if (!Get.isRegistered<SendSchedulePresetService>()) return;
    final service = Get.find<SendSchedulePresetService>();
    Get.bottomSheet(
      SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(16),
          child: Obx(() {
            if (service.scheduled.isEmpty) {
              return const SizedBox(
                height: 140,
                child: Center(child: Text('No scheduled sends')),
              );
            }
            return ListView.separated(
              shrinkWrap: true,
              itemCount: service.scheduled.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final item = service.scheduled[index];
                return ListTile(
                  title: Text(item.label),
                  subtitle: Text(
                    '${item.fileCount} files - ${item.runAt.toLocal()}',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => service.cancelScheduled(item.id),
                  ),
                );
              },
            );
          }),
        ),
      ),
      isScrollControlled: true,
    );
  }
}
