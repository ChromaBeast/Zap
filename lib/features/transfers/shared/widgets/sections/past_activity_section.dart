import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:intl/intl.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/models/history_activity_preview_entry.dart';
import 'package:zap/features/transfers/history/widgets/history_item_widget_parts.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/widgets/surfaces/section_header.dart';

class PastActivitySection extends StatefulWidget {
  const PastActivitySection({super.key});

  @override
  State<PastActivitySection> createState() => _PastActivitySectionState();
}

class _PastActivitySectionState extends State<PastActivitySection> {
  bool _isActivated = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _isActivated = true;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isActivated) {
      return const SizedBox.shrink();
    }

    final historyController = Zap.maybeFind<HistoryFeatureState>(
      from: 'PastActivitySection.build.historyController',
    );
    final mainController = Zap.maybeFind<MainShellState>(
      from: 'PastActivitySection.build.mainController',
    );
    if (historyController == null || mainController == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final entries = historyController.recentActivityEntries(limit: 5);
      if (entries.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            title: 'Past activity',
            icon: Icons.history_rounded,
            actionLabel: 'See all',
            onActionTap: mainController.showHistory,
          ),
          const SizedBox(height: 16),
          Text(
            'Completed, cancelled, and timed-out transfers stay here after they leave the live queue.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.68),
                  height: 1.35,
                ),
          ),
          const SizedBox(height: 12),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _PastActivityCard(
                entry: entry,
                controller: historyController,
              );
            },
          ),
          const SizedBox(height: 16),
        ],
      );
    });
  }
}

class _PastActivityCard extends StatelessWidget {
  const _PastActivityCard({
    required this.entry,
    required this.controller,
  });

  final HistoryActivityPreviewEntry entry;
  final HistoryFeatureState controller;

  @override
  Widget build(BuildContext context) {
    final presentation = historyStatusPresentationForBatch(
      entry.items,
      metadata: entry.metadata,
    );
    final iconBg = presentation.color.withValues(alpha: 0.12);
    final title = entry.title;
    final subtitle = entry.peerLabel;
    final totalSize = FileSizeFormatter.format(entry.totalBytes);
    final timestamp = DateFormat('MMM d, j.m')
        .format(entry.metadata?.completedAt ?? entry.timestamp);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () {
          if (entry.isBatch) {
            TransferProofSheet.showForBatch(
              title,
              entry.items,
              entry.metadata,
            );
          } else {
            TransferProofSheet.showForEntry(entry.primaryItem, controller);
          }
        },
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: Theme.of(context).dividerColor.withValues(alpha: 0.72),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 18,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HistoryDirectionIcon(
                item: entry.primaryItem,
                iconBg: iconBg,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurface
                                .withValues(alpha: 0.64),
                          ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _StatusBadge(
                          label: presentation.label,
                          color: presentation.color,
                        ),
                        _InfoBadge(label: totalSize),
                        _InfoBadge(label: timestamp),
                      ],
                    ),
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  const _InfoBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: AppTheme.primaryColor,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
