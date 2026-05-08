import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/features/transfers/history/widgets/history_header.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);
    final args = AppResources.arguments;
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
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: HistoryHeader(),
              ),
              Expanded(
                child: AppSignalBuilder(() {
                  final analytics = controller.analytics;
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
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                          child: _AnalyticsCard(
                            total: analytics.total,
                            sent: analytics.sentCount,
                            received: analytics.receivedCount,
                            success: analytics.successCount,
                            failed: analytics.failureCount,
                            totalBytes: analytics.totalBytes,
                            trendDelta: analytics.trendDeltaCount,
                            trendPercent: analytics.trendPercent,
                          ),
                        ),
                        Expanded(
                          child: HistoryTimelineList(
                            history: controller.filteredHistory,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
              AppSignalBuilder(() {
                final bulk = controller.bulkState.value;
                if (!bulk.enabled || bulk.ids.isEmpty) {
                  return const SizedBox.shrink();
                }
                return SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: controller.resendSelectedEntries,
                            icon: const Icon(Icons.redo_rounded),
                            label: Text('Resend (${bulk.ids.length})'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmBulkRemove(
                              context,
                              count: bulk.ids.length,
                              deleteFile: false,
                              onConfirm: controller.removeSelectedEntries,
                            ),
                            icon: const Icon(Icons.delete_outline_rounded),
                            label: Text('Remove (${bulk.ids.length})'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _confirmBulkRemove(
                              context,
                              count: bulk.ids.length,
                              deleteFile: true,
                              onConfirm: () => controller.removeSelectedEntries(
                                deleteFile: true,
                              ),
                            ),
                            icon: const Icon(Icons.delete_forever_rounded),
                            label: const Text('Delete Files'),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({
    required this.total,
    required this.sent,
    required this.received,
    required this.success,
    required this.failed,
    required this.totalBytes,
    required this.trendDelta,
    required this.trendPercent,
  });

  final int total;
  final int sent;
  final int received;
  final int success;
  final int failed;
  final int totalBytes;
  final int trendDelta;
  final double trendPercent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: theme.dividerColor.withValues(alpha: 0.75)),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 8,
        children: [
          _badge(context, 'Total', '$total'),
          _badge(context, 'Sent', '$sent'),
          _badge(context, 'Received', '$received'),
          _badge(context, 'Success', '$success'),
          _badge(context, 'Failed', '$failed'),
          _badge(context, 'Volume', FileSizeFormatter.format(totalBytes)),
          _badge(
            context,
            'Trend (7d)',
            '${trendDelta >= 0 ? '+' : ''}$trendDelta (${trendPercent.toStringAsFixed(0)}%)',
          ),
        ],
      ),
    );
  }

  Widget _badge(BuildContext context, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(999),
        color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
      ),
      child: Text('$label: $value'),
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
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Confirm'),
        ),
      ],
    ),
  );
  if (confirmed == true) {
    await onConfirm();
  }
}
