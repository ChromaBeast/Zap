import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_confirm_sheet.dart';
import 'package:zap/core/widgets/app_empty_state.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/features/transfers/history/widgets/bulk_action_bar.dart';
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
  void initState() {
    super.initState();
    // Fix H7: consume the search route-arg handoff after the first frame so
    // controller state is never mutated during build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _applySearchHandoff());
  }

  void _applySearchHandoff() {
    final args = Zap.arguments;
    if (args is Map && args['historySearch'] is String) {
      final incoming = (args['historySearch'] as String).trim();
      final controller = ref.read(historyStateProvider);
      if (incoming.isNotEmpty && controller.searchQuery.value != incoming) {
        controller.searchQuery.value = incoming;
      }
    }
  }

  void _confirmDeleteSelected(BuildContext context, int count) {
    // Deleting local files is irreversible; confirm first (same as single-item
    // delete in HistoryItemWidget).
    AppConfirmSheet.show<void>(
      context: context,
      title: 'Delete files',
      body: '$count selected transfers will be permanently deleted from this '
          'device and removed from history.',
      confirmLabel: 'Delete',
      destructive: true,
      onConfirm: () => ref
          .read(historyStateProvider)
          .removeSelectedEntries(deleteFile: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(historyStateProvider);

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
                child: Stack(
                  children: [
                    AppSignalBuilder(() {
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
                    AppSignalBuilder(() {
                      final bulk = controller.bulkState.value;
                      if (!bulk.enabled) return const SizedBox.shrink();
                      final count = bulk.ids.length;
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: SafeArea(
                          top: false,
                          child: Padding(
                            padding:
                                const EdgeInsets.only(bottom: AppTokens.space16),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 560),
                              child: BulkActionBar(
                                count: count,
                                visible: count > 0,
                                onResend: controller.resendSelectedEntries,
                                onRemove: () =>
                                    controller.removeSelectedEntries(),
                                onDelete: () =>
                                    _confirmDeleteSelected(context, count),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
