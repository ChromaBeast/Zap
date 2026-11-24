import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_batch_item_widget.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/shared/services/transfer/history/transfer_history_metadata_service.dart';
import 'package:zap/shared/database/database.dart';

abstract class HistoryTimelineRow {
  const HistoryTimelineRow();

  Widget build(BuildContext context);
}

class HistoryTimelineHeaderRow extends HistoryTimelineRow {
  const HistoryTimelineHeaderRow(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return HistorySectionLabel(
      label,
      padding: const EdgeInsets.fromLTRB(0, 16, 0, 8),
    );
  }
}

class HistoryTimelineItemRow extends HistoryTimelineRow {
  const HistoryTimelineItemRow(this.item, {this.onSelect, this.selectedId});

  final TransferHistoryTableData item;
  final ValueChanged<TransferHistoryTableData>? onSelect;
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    return HistoryItemWidget(
      item: item,
      onSelect: onSelect,
      highlighted: selectedId != null && selectedId == item.id,
    );
  }
}

class HistoryTimelineBatchRow extends HistoryTimelineRow {
  const HistoryTimelineBatchRow({
    required this.items,
    required this.metadata,
    this.flat = false,
  });

  final List<TransferHistoryTableData> items;
  final TransferHistoryMetadata? metadata;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    return HistoryBatchItemWidget(
      items: items,
      metadata: metadata,
      rounded: flat,
    );
  }
}

/// One date section's rows. Mobile: a single surface card (r20) with hairline
/// dividers. Desktop split (flat): rows on the pane background.
class HistoryTimelineGroupRow extends HistoryTimelineRow {
  const HistoryTimelineGroupRow(this.rows, {this.flat = false});

  final List<HistoryTimelineRow> rows;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    if (flat) {
      return Column(
        children: [
          for (final row in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: row.build(context),
            ),
        ],
      );
    }
    final divider = AppTokens.subtleBorderFor(context);
    return Container(
      decoration: historyCardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: divider),
            rows[i].build(context),
          ],
        ],
      ),
    );
  }
}

class HistoryTimelineSectionGapRow extends HistoryTimelineRow {
  const HistoryTimelineSectionGapRow();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 12);
}

List<HistoryTimelineRow> buildHistoryTimelineRows({
  required List<TransferHistoryTableData> history,
  required HistoryFeatureState controller,
  ValueChanged<TransferHistoryTableData>? onSelect,
  String? selectedId,
}) {
  final grouped = <String, List<TransferHistoryTableData>>{};
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final yesterday = today.subtract(const Duration(days: 1));

  for (final item in history) {
    final date = item.timestamp;
    final day = DateTime(date.year, date.month, date.day);
    final key =
        day == today ? 'Today' : (day == yesterday ? 'Yesterday' : 'Earlier');
    grouped.putIfAbsent(key, () => []).add(item);
  }

  final orderedKeys =
      ['Today', 'Yesterday', 'Earlier'].where(grouped.containsKey).toList();

  final rows = <HistoryTimelineRow>[];
  for (var sectionIndex = 0;
      sectionIndex < orderedKeys.length;
      sectionIndex++) {
    final key = orderedKeys[sectionIndex];
    final items = grouped[key]!;
    rows.add(HistoryTimelineHeaderRow(key));
    rows.add(HistoryTimelineGroupRow(
      _buildSectionRows(items, controller, onSelect, selectedId),
      flat: onSelect != null,
    ));
    if (sectionIndex < orderedKeys.length - 1) {
      rows.add(const HistoryTimelineSectionGapRow());
    }
  }
  return rows;
}

List<HistoryTimelineRow> _buildSectionRows(
  List<TransferHistoryTableData> items,
  HistoryFeatureState controller,
  ValueChanged<TransferHistoryTableData>? onSelect,
  String? selectedId,
) {
  final rows = <HistoryTimelineRow>[];
  final consumedIds = <String>{};

  for (final item in items) {
    if (consumedIds.contains(item.id)) continue;

    final metadata = controller.metadataFor(item);
    final batchId = metadata?.batchId;
    final batchItems = controller.entriesForBatch(batchId);
    if (batchId != null && batchItems.length > 1) {
      rows.add(
        HistoryTimelineBatchRow(
          items: batchItems,
          metadata: metadata,
          flat: onSelect != null,
        ),
      );
      consumedIds.addAll(batchItems.map((entry) => entry.id));
      continue;
    }

    rows.add(HistoryTimelineItemRow(item,
        onSelect: onSelect, selectedId: selectedId));
    consumedIds.add(item.id);
  }

  return rows;
}
