import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';
import 'package:unishare_app/features/transfers/history/widgets/history_batch_item_widget.dart';
import 'package:unishare_app/features/transfers/history/widgets/history_item_widget.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

class HistoryTimelineList extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  const HistoryTimelineList({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HistoryController>();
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

    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: appContentMaxWidth(constraints.maxWidth),
            ),
            child: ListView.builder(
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
                    ..._buildSectionItems(items, controller),
                    if (sectionIndex < keys.length - 1)
                      const SizedBox(height: 8),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildSectionItems(
    List<TransferHistoryTableData> items,
    HistoryController controller,
  ) {
    final widgets = <Widget>[];
    final consumedIds = <String>{};
    for (final item in items) {
      if (consumedIds.contains(item.id)) continue;
      final metadata = controller.metadataFor(item);
      final batchId = metadata?.batchId;
      final batchItems = controller.entriesForBatch(batchId);
      if (batchId != null && batchItems.length > 1) {
        widgets.add(
          HistoryBatchItemWidget(
            items: batchItems,
            metadata: metadata,
          ),
        );
        consumedIds.addAll(batchItems.map((entry) => entry.id));
        continue;
      }
      widgets.add(HistoryItemWidget(item: item));
      consumedIds.add(item.id);
    }
    return widgets;
  }
}
