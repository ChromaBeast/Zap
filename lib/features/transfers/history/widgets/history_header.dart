import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);

    return AppSignalBuilder(() {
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
            color: AppTokens.signalRose,
            onTap: () => controller.clearHistory(),
            tooltip: AppCopy.text('ui3813826e'),
          ),
        ],
      );
    });
  }
}
