import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/features/transfers/history/widgets/history_header.dart';
import 'package:zap/features/transfers/history/widgets/history_category_chips.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(historyStateProvider);
    final args = Zap.arguments;
    if (args is Map && args['historySearch'] is String) {
      final incoming = (args['historySearch'] as String).trim();
      if (incoming.isNotEmpty && controller.searchQuery.value != incoming) {
        controller.searchQuery.value = incoming;
      }
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: HistoryHeader(),
              ),
              AppSignalBuilder(() => ResponsiveContent(
                padding: EdgeInsets.zero,
                child: HistoryCategoryChips(controller: controller),
              )),
              Expanded(
                child: AppSignalBuilder(() {
                  if (controller.filteredHistory.isEmpty) {
                    return const ResponsiveContent(
                      child: AppEmptyState(
                        title: 'No transfers yet',
                        subtitle:
                            'Completed, failed, timed-out, and cancelled transfers will show up here so you can reopen, resend, and recover them quickly.',
                        iconData: Icons.history_toggle_off_rounded,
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
