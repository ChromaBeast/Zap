import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/widgets/zap_app_bar.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/features/transfers/history/widgets/history_analytics_chart.dart';
import 'package:zap/features/transfers/history/widgets/history_header.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);
    final args = Zap.arguments;
    if (args is Map && args['historySearch'] is String) {
      final incoming = (args['historySearch'] as String).trim();
      if (incoming.isNotEmpty && controller.searchQuery.value != incoming) {
        controller.searchQuery.value = incoming;
      }
    }

    return Scaffold(
      backgroundColor: AppColors.getSurfaceAlt(context),
      appBar: ZapAppBar(
        titleText: 'Transfer History',
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.trash2, size: 20),
            color: AppColors.error,
            onPressed: () => controller.clearHistory(),
          ),
        ],
      ),
      body: AppScreenBackground(
        child: AppSignalBuilder(() {
          final historyList = controller.filteredHistory;
          final bulk = controller.bulkState.value;
          final showBulk = bulk.enabled && bulk.ids.isNotEmpty;

          if (historyList.isEmpty) {
            return const ZapEmptyState(
              iconData: LucideIcons.history,
              headline: 'No transfers yet',
              subtext: 'Completed, failed, timed-out, and cancelled transfers will show up here.',
            );
          }

          return Stack(
            children: [
              Column(
                children: [
                  const ResponsiveContent(
                    padding: EdgeInsets.zero,
                    child: HistoryHeader(),
                  ),
                  Expanded(
                    child: ResponsiveContent(
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            child: ZapCard(
                              child: HistoryAnalyticsChart(history: historyList),
                            ),
                          ),
                          Expanded(
                            child: Padding(
                              padding: EdgeInsets.only(
                                bottom: showBulk ? 90.0 : 0.0,
                              ),
                              child: HistoryTimelineList(
                                history: historyList,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: AnimatedSlide(
                  offset: showBulk ? Offset.zero : const Offset(0, 1.5),
                  duration: const Duration(milliseconds: 280),
                  curve: Curves.easeInOut,
                  child: Container(
                    decoration: BoxDecoration(
                      color: AppColors.getSurface(context),
                      border: Border(
                        top: BorderSide(
                          color: AppColors.getBorder(context),
                          width: 1,
                        ),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 10,
                          offset: const Offset(0, -4),
                        ),
                      ],
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.md,
                      vertical: AppSpacing.sm,
                    ),
                    child: SafeArea(
                      top: false,
                      child: Row(
                        children: [
                          Expanded(
                            child: ZapButton(
                              label: 'Resend (${bulk.ids.length})',
                              variant: ZapButtonVariant.primary,
                              onTap: controller.resendSelectedEntries,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ZapButton(
                              label: 'Remove',
                              variant: ZapButtonVariant.secondary,
                              onTap: () => _confirmBulkRemove(
                                context,
                                count: bulk.ids.length,
                                deleteFile: false,
                                onConfirm: () => controller.removeSelectedEntries(deleteFile: false),
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: ZapButton(
                              label: 'Delete Files',
                              variant: ZapButtonVariant.destructive,
                              onTap: () => _confirmBulkRemove(
                                context,
                                count: bulk.ids.length,
                                deleteFile: true,
                                onConfirm: () => controller.removeSelectedEntries(
                                  deleteFile: true,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

Future<void> _confirmBulkRemove(
  BuildContext context, {
  required int count,
  required bool deleteFile,
  required Future<void> Function() onConfirm,
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => AlertDialog(
      title: Text(deleteFile ? 'Delete Files' : 'Remove History Entries'),
      content: Text(
        deleteFile
            ? 'Delete $count selected file entries and their files from disk? This cannot be undone.'
            : 'Remove $count selected entries from history?',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            'Confirm',
            style: TextStyle(
              color: deleteFile ? AppColors.error : AppColors.primary,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await onConfirm();
  }
}
