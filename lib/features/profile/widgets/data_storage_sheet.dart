import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/utils/file_size_formatter.dart';
import 'package:unishare_app/features/profile/controllers/profile_controller.dart';

/// Bottom sheet showing data & storage statistics with a clear-history option.
class DataStorageSheet extends StatelessWidget {
  const DataStorageSheet({super.key});

  static void show() {
    Get.bottomSheet(
      const DataStorageSheet(),
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProfileController>();
    final cardColor = Theme.of(context).cardColor;
    final dividerColor = Theme.of(context).dividerColor;
    final textColor = Theme.of(context).colorScheme.onSurface;

    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: dividerColor,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Data & Storage',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          const SizedBox(height: 20),
          Obx(() => _StatsGrid(controller: controller)),
          const SizedBox(height: 28),
          _ClearHistoryButton(controller: controller),
        ],
      ),
    );
  }
}

class _StatsGrid extends StatelessWidget {
  final ProfileController controller;
  const _StatsGrid({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _StatRow(
          icon: Icons.swap_horiz,
          label: 'Total Transfers',
          value: '${controller.totalFiles.value} files',
        ),
        const SizedBox(height: 12),
        _StatRow(
          icon: Icons.upload_outlined,
          label: 'Data Sent',
          value: FileSizeFormatter.format(controller.totalBytesSent.value),
        ),
        const SizedBox(height: 12),
        _StatRow(
          icon: Icons.download_outlined,
          label: 'Data Received',
          value: FileSizeFormatter.format(controller.totalBytesReceived.value),
        ),
        const SizedBox(height: 12),
        _StatRow(
          icon: Icons.storage_outlined,
          label: 'Total Data Moved',
          value: FileSizeFormatter.format(controller.totalBytes),
        ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _StatRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final bgColor = Theme.of(context).scaffoldBackgroundColor;
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.1);
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppTheme.primaryColor, size: 18),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              label,
              style: TextStyle(color: subtitleColor, fontSize: 14),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: textColor,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}

class _ClearHistoryButton extends StatelessWidget {
  final ProfileController controller;
  const _ClearHistoryButton({required this.controller});

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () => _confirm(context, controller),
      icon: const Icon(Icons.delete_sweep_outlined),
      label: const Text('Clear Transfer History'),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.errorColor,
        side: const BorderSide(color: AppTheme.errorColor),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        minimumSize: const Size(double.infinity, 50),
      ),
    );
  }

  void _confirm(BuildContext context, ProfileController controller) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.55);

    Get.dialog(
      AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Clear History?',
          style: TextStyle(fontWeight: FontWeight.bold, color: textColor),
        ),
        content: Text(
          'This will permanently delete all transfer history records.',
          style: TextStyle(color: subtitleColor),
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: Text('Cancel', style: TextStyle(color: subtitleColor)),
          ),
          ElevatedButton(
            onPressed: () async {
              Get.back();
              Get.back();
              await controller.clearHistory();
              Get.snackbar('Done', 'Transfer history cleared');
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.errorColor),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }
}
