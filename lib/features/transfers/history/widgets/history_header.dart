import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';

class HistoryHeader extends GetView<HistoryController> {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cardColor = theme.cardColor;
    final borderColor = theme.dividerColor.withValues(alpha: 0.72);
    final mutedColor = theme.colorScheme.onSurface.withValues(alpha: 0.5);

    return CustomAppBar(
      title: 'History',
      actions: [
        TextButton.icon(
          onPressed: () => _confirmClearHistory(context),
          style: TextButton.styleFrom(
            foregroundColor: AppTheme.errorColor,
            backgroundColor: AppTheme.errorColor.withValues(alpha: 0.08),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            minimumSize: const Size(0, 44),
          ),
          icon: const Icon(Icons.delete_outline_rounded),
          label: const Text('Clear'),
        ),
      ],
      bottomSpacing: 16,
      bottom: Container(
        decoration: BoxDecoration(
          color: cardColor.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 20,
              offset: const Offset(0, 12),
            ),
          ],
          border: Border.all(color: borderColor),
        ),
        child: TextField(
          onChanged: (value) => controller.searchQuery.value = value,
          style: theme.textTheme.bodyLarge,
          decoration: InputDecoration(
            hintText: 'Search transfers',
            filled: false,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            errorBorder: InputBorder.none,
            prefixIcon: Icon(
              Icons.search_rounded,
              color: mutedColor,
            ),
            prefixIconConstraints:
                const BoxConstraints(minWidth: 48, minHeight: 48),
          ),
        ),
      ),
    );
  }

  void _confirmClearHistory(BuildContext context) {
    Get.defaultDialog(
      title: 'Clear History',
      middleText: 'Are you sure you want to delete all history logs?',
      textConfirm: 'Delete',
      textCancel: 'Cancel',
      confirmTextColor: Colors.white,
      buttonColor: AppTheme.errorColor,
      onConfirm: () {
        controller.clearHistory();
        Get.back();
      },
    );
  }
}
