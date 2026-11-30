import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_batch_item_widget.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget.dart';
import 'package:zap/features/transfers/history/widgets/history_style.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_sections.dart';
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

/// One entry of a date section, built lazily by the list. Mobile: a slice of
/// the section's surface card (r20) — the first slice carries the top
/// corners, the last the bottom ones, and a hairline separates slices.
/// Desktop split (flat): rows on the pane background.
class HistoryTimelineSectionItemRow extends HistoryTimelineRow {
  const HistoryTimelineSectionItemRow(
    this.row, {
    required this.isFirst,
    required this.isLast,
    this.flat = false,
  });

  final HistoryTimelineRow row;
  final bool isFirst;
  final bool isLast;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    if (flat) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: row.build(context),
      );
    }
    final card = historyCardDecoration(context);
    final side = BorderSide(color: AppTokens.subtleBorderFor(context));
    const radius = Radius.circular(AppTokens.r20);
    final borderRadius = BorderRadius.vertical(
      top: isFirst ? radius : Radius.zero,
      bottom: isLast ? radius : Radius.zero,
    );
    return Container(
      decoration: BoxDecoration(
        color: card.color,
        borderRadius: borderRadius,
        // The bottom side of every non-last slice doubles as the divider.
        border: Border(
          left: side,
          right: side,
          top: isFirst ? side : BorderSide.none,
          bottom: side,
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: row.build(context),
    );
  }
}

class HistoryTimelineSectionGapRow extends HistoryTimelineRow {
  const HistoryTimelineSectionGapRow();

  @override
  Widget build(BuildContext context) => const SizedBox(height: 12);
}

/// Flattens the timeline into one row per header / entry so the ListView
/// only builds what is on screen.
List<HistoryTimelineRow> buildHistoryTimelineRows({
  required List<TransferHistoryTableData> history,
  required HistoryFeatureState controller,
  ValueChanged<TransferHistoryTableData>? onSelect,
  String? selectedId,
  DateTime? now,
}) {
  final sections = groupHistoryIntoSections(history, now: now);
  final flat = onSelect != null;
  final rows = <HistoryTimelineRow>[];
  for (var sectionIndex = 0; sectionIndex < sections.length; sectionIndex++) {
    final section = sections[sectionIndex];
    final entries =
        _buildSectionRows(section.items, controller, onSelect, selectedId);
    rows.add(HistoryTimelineHeaderRow(section.label));
    for (var i = 0; i < entries.length; i++) {
      rows.add(HistoryTimelineSectionItemRow(
        entries[i],
        isFirst: i == 0,
        isLast: i == entries.length - 1,
        flat: flat,
      ));
    }
    if (sectionIndex < sections.length - 1) {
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
