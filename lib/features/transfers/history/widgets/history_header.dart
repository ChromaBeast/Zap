import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);

    return AppSignalBuilder(() {
      final bulk = controller.bulkState.value;
      if (bulk.enabled) {
        return _SelectHeader(
          count: bulk.ids.length,
          onClose: () => controller.toggleBulkSelectionMode(false),
        );
      }
      final analytics = controller.analytics;
      final totalFiles = analytics.total;
      final totalVolume = FileSizeFormatter.format(analytics.totalBytes);

      return AppPageHeader(
        title: AppCopy.text('ui7d96597f'),
        subtitle: AppCopy.text('uic25fc0d8', [
          (totalFiles).toString(),
          (analytics.sentCount).toString(),
          (totalVolume).toString()
        ]),
        actions: [
          AppIconButton(
            icon: LucideIcons.trash,
            iconSize: 20,
            color: AppTokens.dangerFor(context),
            onTap: () => controller.clearHistory(),
            tooltip: AppCopy.text('ui3813826e'),
          ),
        ],
      );
    });
  }
}

/// Select mode: tonal close + "N selected" (Display M).
class _SelectHeader extends StatelessWidget {
  const _SelectHeader({required this.count, required this.onClose});

  final int count;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Row(
        children: [
          AppIconButton(
            icon: LucideIcons.x,
            iconSize: 20,
            color: AppTokens.textFor(context),
            onTap: onClose,
            tooltip: AppCopy.text('ui35afca3b'),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              AppCopy.text('ui3826ddde', [count.toString()]),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTokens.displayMd.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
