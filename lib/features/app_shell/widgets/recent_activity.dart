import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

class RecentActivity extends StatelessWidget {
  const RecentActivity({super.key});

  @override
  Widget build(BuildContext context) {
    final historyController = Zap.maybeFind<HistoryFeatureState>();
    final mainController = Zap.maybeFind<MainShellState>();

    if (historyController == null || mainController == null) {
      return const SizedBox.shrink();
    }

    return AppSignalBuilder(() {
      final entries = historyController.recentActivityEntries(limit: 3);

      if (entries.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ZapSectionHeader(
              title: 'Recent',
              actionLabel: 'See all',
              onAction: mainController.showHistory,
            ),
            const SizedBox(height: ZapTokens.space8),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: ZapTokens.space20),
              child: ZapEmptyState(
                title: 'No recent activity',
                subtitle: 'Your completed transfers will appear here.',
              ),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ZapSectionHeader(
            title: 'Recent',
            actionLabel: 'See all',
            onAction: mainController.showHistory,
          ),
          const SizedBox(height: ZapTokens.space8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space8),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final presentation = historyStatusPresentationForBatch(
                entry.items,
                metadata: entry.metadata,
              );
              final totalSize = FileSizeFormatter.format(entry.totalBytes);

              return ZapTransferTile(
                fileName: entry.title,
                sizeLabel: totalSize,
                peerName: entry.peerLabel,
                timestamp: entry.metadata?.completedAt ?? entry.timestamp,
                status: presentation.label.toLowerCase() == 'completed'
                    ? ZapStatus.success
                    : ZapStatus.error,
                direction: !entry.items.first.isSender
                    ? ZapTransferDirection.received
                    : ZapTransferDirection.sent,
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
        ],
      );
    });
  }
}
