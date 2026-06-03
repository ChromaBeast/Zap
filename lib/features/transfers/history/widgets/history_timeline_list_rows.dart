import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_batch_item_widget.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget.dart';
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
    final TextStyle style = switch (label.toLowerCase()) {
      'today' => ZapTokens.titleMd.copyWith(
          color: ZapTokens.textFor(context),
        ),
      'yesterday' => ZapTokens.titleMd.copyWith(
          color: ZapTokens.mutedTextFor(context),
        ),
      _ => ZapTokens.label.copyWith(
          color: ZapTokens.tertiaryTextFor(context),
        ),
    };

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Text(
        label,
        style: style,
      ),
    );
  }
}

class HistoryTimelineItemRow extends HistoryTimelineRow {
  const HistoryTimelineItemRow(this.item);

  final TransferHistoryTableData item;

  @override
  Widget build(BuildContext context) {
    return HistoryItemWidget(item: item);
  }
}

class HistoryTimelineBatchRow extends HistoryTimelineRow {
  const HistoryTimelineBatchRow({
    required this.items,
    required this.metadata,
  });

  final List<TransferHistoryTableData> items;
  final TransferHistoryMetadata? metadata;

  @override
  Widget build(BuildContext context) {
    return HistoryBatchItemWidget(
      items: items,
      metadata: metadata,
    );
  }
}

class HistoryTimelineSectionGapRow extends HistoryTimelineRow {
  const HistoryTimelineSectionGapRow();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 8);
}

List<HistoryTimelineRow> buildHistoryTimelineRows({
  required List<TransferHistoryTableData> history,
  required HistoryFeatureState controller,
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
    rows.addAll(_buildSectionRows(items, controller));
    if (sectionIndex < orderedKeys.length - 1) {
      rows.add(const HistoryTimelineSectionGapRow());
    }
  }
  return rows;
}

List<HistoryTimelineRow> _buildSectionRows(
  List<TransferHistoryTableData> items,
  HistoryFeatureState controller,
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
        ),
      );
      consumedIds.addAll(batchItems.map((entry) => entry.id));
      continue;
    }

    rows.add(HistoryTimelineItemRow(item));
    consumedIds.add(item.id);
  }

  return rows;
}
