import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/core/utils/file_size_formatter.dart';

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
                      .withValues(alpha: 0.6),
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  letterSpacing: 0.2,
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
    final borderColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.08);
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final iconBg = AppTheme.primaryColor.withValues(alpha: 0.12);
    final statusColor =
        isSuccess ? Colors.green : (isFailed ? AppTheme.errorColor : AppTheme.primaryColor);
    final statusText =
        isSuccess ? 'Completed' : (isFailed ? 'Failed' : 'In progress');
    final sizeText = FileSizeFormatter.format(item.fileSize);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.02),
            blurRadius: 8,
            offset: const Offset(0, 3),
          )
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(9),
            decoration: BoxDecoration(
              color: item.isSender
                  ? iconBg
                  : Colors.green.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              item.isSender ? Icons.arrow_upward : Icons.arrow_downward,
              color: item.isSender ? AppTheme.primaryColor : Colors.green,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.fileName,
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15),
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Text(
                  item.userOrDeviceName,
                  style: TextStyle(color: subtitleColor, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  statusText,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.1,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                DateFormat.jm().format(item.timestamp),
                style: TextStyle(color: subtitleColor, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                sizeText,
                style: TextStyle(color: subtitleColor, fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
