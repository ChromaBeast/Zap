import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);

    return AppSignalBuilder(() {
      final analytics = controller.analytics;
      final totalFiles = analytics.total;
      final totalVolume = FileSizeFormatter.format(analytics.totalBytes);

      return CustomAppBar(
        title: 'History',
        subtitle: '$totalFiles transfers  •  ${analytics.sentCount} sent  •  $totalVolume volume',
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.trash_2, size: 20),
            color: AppTokens.signalRose,
            onPressed: () => controller.clearHistory(),
            tooltip: 'Clear History',
          ),
        ],
      );
    });
  }
}
