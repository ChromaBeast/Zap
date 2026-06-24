import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class HistoryHeader extends ConsumerWidget {
  const HistoryHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(historyStateProvider);

    return AppSignalBuilder(() {
      final analytics = controller.analytics;
      final totalFiles = analytics.total;
      final totalVolume = FileSizeFormatter.format(analytics.totalBytes);

      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: ZapTokens.space20,
          vertical: ZapTokens.space12,
        ),
        decoration: BoxDecoration(
          color: ZapTokens.cardFor(context),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(ZapTokens.radiusLg),
          ),
          border: Border(
            bottom: BorderSide(
              color: ZapTokens.borderFor(context),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$totalFiles transfers  •  ${analytics.sentCount} sent  •  $totalVolume volume',
                style: ZapTokens.bodyMd.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ),
            IconButton(
              icon: const Icon(LucideIcons.trash_2, size: 18),
              color: ZapTokens.signalRose,
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(),
              onPressed: () => controller.clearHistory(),
              tooltip: 'Clear History',
            ),
          ],
        ),
      );
    });
  }
}
