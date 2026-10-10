import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/shared/services/system/history/history_presentation.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/shared/utils/file_type_utils.dart';

/// Skeleton section shown while the history service is initialising.
class _RecentActivitySkeleton extends StatelessWidget {
  const _RecentActivitySkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: AppTokens.space20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppLoadingSkeleton(height: 16, width: 80),
          SizedBox(height: AppTokens.space12),
          _SkeletonTile(),
          SizedBox(height: AppTokens.space8),
          _SkeletonTile(),
          SizedBox(height: AppTokens.space8),
          _SkeletonTile(),
        ],
      ),
    );
  }
}

class _SkeletonTile extends StatelessWidget {
  const _SkeletonTile();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AppLoadingSkeleton(width: 40, height: 40, radius: 12),
        const SizedBox(width: AppTokens.space12),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppLoadingSkeleton(height: 13),
              SizedBox(height: AppTokens.space8),
              AppLoadingSkeleton(height: 11, width: 120),
            ],
          ),
        ),
      ],
    );
  }
}

class RecentActivity extends ConsumerWidget {
  const RecentActivity({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(historyStateProvider);
    ref.watch(mainShellStateProvider);
    final historyController = Zap.maybeFind<HistoryFeatureState>();
    final mainController = Zap.maybeFind<MainShellState>();

    if (historyController == null || mainController == null) {
      return const _RecentActivitySkeleton();
    }

    return AppSignalBuilder(() {
      final entries = historyController.recentActivityEntries(limit: 3);

      if (entries.isEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppSectionHeader(
              title: AppCopy.text('ui50e888fe'),
              actionLabel: 'See all',
              onAction: mainController.showHistory,
            ),
            const SizedBox(height: AppTokens.space8),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: AppTokens.space20),
              child: AppEmptyState(
                title: AppCopy.text('ui708cee6e'),
                subtitle: AppCopy.text('ui9e549ac6'),
              ),
            ),
          ],
        );
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: AppCopy.text('ui50e888fe'),
            actionLabel: 'See all',
            onAction: mainController.showHistory,
          ),
          const SizedBox(height: AppTokens.space8),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.space8),
            itemCount: entries.length,
            itemBuilder: (context, index) {
              final entry = entries[index];
              final presentation = historyStatusPresentationForBatch(
                entry.items,
                metadata: entry.metadata,
              );
              final totalSize = FileSizeFormatter.format(entry.totalBytes);

              return AppTransferTile(
                fileName: entry.title,
                sizeLabel: totalSize,
                peerName: entry.peerLabel,
                timestamp: entry.metadata?.completedAt ?? entry.timestamp,
                status: presentation.label.toLowerCase() == 'completed'
                    ? AppStatus.success
                    : AppStatus.error,
                direction: !entry.items.first.isSender
                    ? AppTransferDirection.received
                    : AppTransferDirection.sent,
                onTap: () {
                  if (entry.isBatch) {
                    TransferProofSheet.showForBatch(
                      entry.title,
                      entry.items,
                      entry.metadata,
                    );
                  } else {
                    FileTypeUtils.handleTap(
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
