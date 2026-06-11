import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/widgets/feedback/empty_state_widget.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/transfers/history/widgets/history_analytics_chart.dart';
import 'package:zap/features/transfers/history/widgets/history_header.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_list.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/features/transfers/shared/services/transfer/workflow/transfer_workflow_models.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

enum _HistoryView { analytics, timeline, proofs }

class HistoryScreen extends ConsumerStatefulWidget {
  const HistoryScreen({super.key});

  @override
  ConsumerState<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends ConsumerState<HistoryScreen> {
  _HistoryView _selectedView = _HistoryView.timeline;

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
                        _HistoryViewSelector(
                          selected: _selectedView,
                          onChanged: (view) {
                            setState(() => _selectedView = view);
                          },
                        ),
                        Expanded(
                          child: switch (_selectedView) {
                            _HistoryView.analytics => _HistoryAnalyticsView(
                                analytics: analytics,
                                history: controller.filteredHistory,
                              ),
                            _HistoryView.timeline => HistoryTimelineList(
                                history: controller.filteredHistory,
                              ),
                            _HistoryView.proofs => _ProofArchiveList(
                                controller: controller,
                                history: controller.filteredHistory,
                              ),
                          },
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

class _HistoryViewSelector extends StatelessWidget {
  const _HistoryViewSelector({
    required this.selected,
    required this.onChanged,
  });

  final _HistoryView selected;
  final ValueChanged<_HistoryView> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: SegmentedButton<_HistoryView>(
        segments: const [
          ButtonSegment(
            value: _HistoryView.analytics,
            icon: Icon(Icons.query_stats_rounded),
            label: Text('Analytics'),
          ),
          ButtonSegment(
            value: _HistoryView.timeline,
            icon: Icon(Icons.timeline_rounded),
            label: Text('Timeline'),
          ),
          ButtonSegment(
            value: _HistoryView.proofs,
            icon: Icon(Icons.verified_rounded),
            label: Text('Proofs'),
          ),
        ],
        selected: {selected},
        onSelectionChanged: (value) => onChanged(value.first),
        showSelectedIcon: false,
      ),
    );
  }
}

class _HistoryAnalyticsView extends StatelessWidget {
  const _HistoryAnalyticsView({
    required this.analytics,
    required this.history,
  });

  final HistoryAnalyticsSnapshot analytics;
  final List<TransferHistoryTableData> history;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
      children: [
        _AnalyticsCard(
          total: analytics.total,
          sent: analytics.sentCount,
          received: analytics.receivedCount,
          success: analytics.successCount,
          failed: analytics.failureCount,
          totalBytes: analytics.totalBytes,
          trendDelta: analytics.trendDeltaCount,
          trendPercent: analytics.trendPercent,
        ),
        const SizedBox(height: ZapTokens.space12),
        ZapCard(
          child: HistoryAnalyticsChart(
            history: history,
          ),
        ),
      ],
    );
  }
}

class _ProofArchiveList extends StatelessWidget {
  const _ProofArchiveList({
    required this.controller,
    required this.history,
  });

  final HistoryFeatureState controller;
  final List<TransferHistoryTableData> history;

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final item = history[index];
        final metadata = controller.metadataFor(item);
        final verified = metadata?.isVerified == true;
        return Padding(
          padding: const EdgeInsets.only(bottom: ZapTokens.space8),
          child: ZapCard(
            onTap: () => TransferProofSheet.showForEntry(item, controller),
            padding: const EdgeInsets.all(ZapTokens.space12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: (verified
                            ? ZapTokens.signalGreen
                            : ZapTokens.signalAmber)
                        .withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    verified
                        ? Icons.verified_rounded
                        : Icons.receipt_long_rounded,
                    color: verified
                        ? ZapTokens.signalGreen
                        : ZapTokens.signalAmber,
                  ),
                ),
                const SizedBox(width: ZapTokens.space12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ZapTokens.titleMd.copyWith(
                          color: ZapTokens.textFor(context),
                        ),
                      ),
                      const SizedBox(height: ZapTokens.space4),
                      Text(
                        '${metadata?.routeLabel ?? 'Unknown route'} - ${metadata?.verificationState.label ?? 'Not verified'}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: ZapTokens.bodyMd.copyWith(
                          color: ZapTokens.mutedTextFor(context),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: ZapTokens.space12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      FileSizeFormatter.format(item.fileSize),
                      style: ZapTokens.label.copyWith(
                        color: ZapTokens.textFor(context),
                      ),
                    ),
                    const SizedBox(height: ZapTokens.space4),
                    Text(
                      'Receipt',
                      style: ZapTokens.label.copyWith(
                        color: ZapTokens.signalBlue,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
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
