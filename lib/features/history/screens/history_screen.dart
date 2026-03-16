import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/features/history/widgets/history_header.dart';
import 'package:unishare_app/features/history/widgets/history_timeline_list.dart';

class HistoryScreen extends GetView<HistoryController> {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            const HistoryHeader(),
            Expanded(
              child: Obx(() {
                if (controller.filteredHistory.isEmpty) {
                  return _buildEmptyState(context);
                }
                return HistoryTimelineList(history: controller.filteredHistory);
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final subtitleColor =
        Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.35);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.history_toggle_off, size: 60, color: subtitleColor),
          const SizedBox(height: 16),
          Text(
            'No transfers yet',
            style: TextStyle(color: subtitleColor, fontSize: 16),
          ),
        ],
      ),
    );
  }
}
