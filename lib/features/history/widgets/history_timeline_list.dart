import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/database/database.dart';

class HistoryTimelineList extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  const HistoryTimelineList({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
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
            ...items.map((item) => HistoryItemWidget(item: item)),
            if (sectionIndex < keys.length - 1) const SizedBox(height: 8),
          ],
        );
      },
    );
  }
}

class HistoryItemWidget extends StatelessWidget {
  final TransferHistoryTableData item;

  const HistoryItemWidget({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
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
}
