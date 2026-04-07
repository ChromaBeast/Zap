import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/features/transfers/history/controllers/history_controller.dart';
import 'package:zap/features/transfers/history/widgets/history_header.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryScreen extends GetView<HistoryController> {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: HistoryHeader(),
              ),
              Expanded(
                child: Obx(() {
                  if (controller.filteredHistory.isEmpty) {
                    return const ResponsiveContent(
                      child: EmptyStateWidget(
                        title: 'No transfers yet',
                        message:
                            'Completed, failed, timed-out, and cancelled transfers will show up here so you can reopen, resend, and recover them quickly.',
                        icon: Icons.history_toggle_off_rounded,
                      ),
                    );
                  }
                  return ResponsiveContent(
                    padding: EdgeInsets.zero,
                    child: HistoryTimelineList(
                      history: controller.filteredHistory,
                    ),
                  );
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
