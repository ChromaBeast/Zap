import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/shared/database/database.dart';
import 'package:unishare_app/features/transfers/history/controllers/history_controller.dart';
import 'package:unishare_app/features/transfers/history/widgets/history_timeline_list_rows.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

class HistoryTimelineList extends StatelessWidget {
  final List<TransferHistoryTableData> history;

  const HistoryTimelineList({super.key, required this.history});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HistoryController>();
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
