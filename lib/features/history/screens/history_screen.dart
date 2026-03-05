import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/database/database.dart';

class HistoryScreen extends GetView<HistoryController> {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            Expanded(
              child: Obx(() {
                if (controller.filteredHistory.isEmpty) {
                  return _buildEmptyState(context);
                }
                return _buildTimelineList(context, controller.filteredHistory);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final cardColor = Theme.of(context).cardColor;
    final textColor = Theme.of(context).colorScheme.onSurface;
    final subtitleColor = textColor.withValues(alpha: 0.1);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: () => Get.back(),
                icon: const Icon(Icons.arrow_back),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                style: const ButtonStyle(
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              ),
              Text(
                'History',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: AppTheme.errorColor),
                onPressed: () => _confirmClearHistory(context),
                tooltip: 'Clear History',
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
              border: Border.all(color: subtitleColor),
            ),
            child: TextField(
              onChanged: (value) => controller.searchQuery.value = value,
              decoration: InputDecoration(
                hintText: 'Search transfers...',
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                icon: Icon(
                  Icons.search,
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 60, color: subtitleColor),
          const SizedBox(height: 16),
          Text(
            'No transfers yet',
            style: TextStyle(color: subtitleColor, fontSize: 16),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineList(
      BuildContext context, List<TransferHistoryTableData> history) {
    final Map<String, List<TransferHistoryTableData>> grouped = {};
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    for (var item in history) {
      final date = item.timestamp;
      final day = DateTime(date.year, date.month, date.day);
      String key;
      if (day == today) {
        key = 'Today';
      } else if (day == yesterday) {
        key = 'Yesterday';
      } else {
        key = 'Earlier';
      }
      grouped.putIfAbsent(key, () => []).add(item);
    }

    final keys = ['Today', 'Yesterday', 'Earlier']
        .where((k) => grouped.containsKey(k))
        .toList();

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      itemCount: keys.length,
      itemBuilder: (context, sectionIndex) {
        final key = keys[sectionIndex];
        final items = grouped[key]!;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                key,
                style: TextStyle(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.55),
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
            ...items.map((item) => _buildHistoryItem(context, item)),
            if (sectionIndex < keys.length - 1) const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Widget _buildHistoryItem(
      BuildContext context, TransferHistoryTableData item) {
    final isSuccess = item.status == 'completed';
    final isFailed = item.status == 'failed';
    final cardColor = Theme.of(context).cardColor;
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.1);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color:
                  item.isSender ? iconBg : Colors.green.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.isSender ? Icons.arrow_upward : Icons.arrow_downward,
              color: item.isSender ? AppTheme.primaryColor : Colors.green,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fileName,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${item.isSender ? 'To' : 'From'}: ${item.userOrDeviceName}',
                  style: TextStyle(color: subtitleColor, fontSize: 12),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (isSuccess)
                const Icon(Icons.check_circle, color: Colors.green, size: 18)
              else if (isFailed)
                const Icon(Icons.error, color: AppTheme.errorColor, size: 18)
              else
                const SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(strokeWidth: 2)),
              const SizedBox(height: 4),
              Text(
                DateFormat.jm().format(item.timestamp),
                style: TextStyle(color: subtitleColor, fontSize: 12),
              ),
            ],
          ),
        ],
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
