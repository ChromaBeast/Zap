import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_list_tile.dart';
import 'package:zap/core/widgets/zap_section_header.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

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
      if (mounted) setState(() => _isActivated = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_isActivated) return const SizedBox.shrink();

    final historyController = Zap.maybeFind<HistoryFeatureState>();
    final mainController = Zap.maybeFind<MainShellState>();
    if (historyController == null || mainController == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final entries = historyController.recentActivityEntries(limit: 5);
      if (entries.isEmpty) return const SizedBox.shrink();

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZapSectionHeader(
            title: 'Recent Activity',
            actionLabel: 'See All',
            onAction: mainController.showHistory,
          ),
          const SizedBox(height: ZapTokens.space8),
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: entries.length,
            separatorBuilder: (_, __) => Divider(
              height: 1,
              thickness: 1,
              color: ZapTokens.borderFor(context),
            ),
            itemBuilder: (context, index) {
              final entry = entries[index];
              final presentation = historyStatusPresentationForBatch(
                entry.items,
                metadata: entry.metadata,
              );
              final totalSize = FileSizeFormatter.format(entry.totalBytes);
              final timestamp = DateFormat('MMM d, h:mm a')
                  .format(entry.metadata?.completedAt ?? entry.timestamp);

              return ZapListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: ZapTokens.elevatedFor(context),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.file_present_rounded,
                    color: ZapTokens.mutedTextFor(context),
                    size: 20,
                  ),
                ),
                title: entry.title,
                subtitle: '${entry.peerLabel} - $totalSize - $timestamp',
                trailing: ZapChip(
                  label: presentation.label,
                  isSelected: presentation.label
                          .toLowerCase()
                          .contains('sent') ||
                      presentation.label.toLowerCase().contains('received') ||
                      presentation.label.toLowerCase().contains('success'),
                ),
                onTap: () {
                  if (entry.isBatch) {
                    TransferProofSheet.showForBatch(
                      entry.title,
                      entry.items,
                      entry.metadata,
                    );
                  } else {
                    TransferProofSheet.showForEntry(
                      entry.primaryItem,
                      historyController,
                    );
                  }
                },
              );
            },
          ),
          const SizedBox(height: ZapTokens.space16),
        ],
      );
    });
  }
}
