import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list_rows.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryTimelineList extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  /// Desktop split view: row taps select for the detail pane.
  final ValueChanged<TransferHistoryTableData>? onSelect;
  final String? selectedId;

  const HistoryTimelineList({
    super.key,
    required this.history,
    this.onSelect,
    this.selectedId,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Zap.find<HistoryFeatureState>();
    final rows = buildHistoryTimelineRows(
      history: history,
      controller: controller,
      onSelect: onSelect,
      selectedId: selectedId,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        return Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: appContentMaxWidth(constraints.maxWidth),
            ),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 120),
              itemCount: rows.length,
              itemBuilder: (context, index) {
                return rows[index].build(context);
              },
            ),
          ),
        );
      },
    );
  }
}
