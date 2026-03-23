import 'package:flutter/material.dart';
import 'package:unishare_app/core/database/database.dart';
import 'package:unishare_app/features/history/widgets/history_item_widget.dart';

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
