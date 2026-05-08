import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list_rows.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryTimelineList extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  const HistoryTimelineList({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final controller = AppResources.find<HistoryFeatureState>();
    final rows = buildHistoryTimelineRows(
      history: history,
      controller: controller,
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
              padding: const EdgeInsets.symmetric(horizontal: 20),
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
