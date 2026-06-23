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
        padding: const EdgeInsets.all(ZapTokens.space16),
        decoration: BoxDecoration(
          color: ZapTokens.cardFor(context),
          borderRadius: const BorderRadius.vertical(
            bottom: Radius.circular(ZapTokens.radiusLg),
          ),
        ),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Transfer Stats',
                  style: ZapTokens.titleMd.copyWith(
                    color: ZapTokens.textFor(context),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(LucideIcons.trash_2, size: 20),
                      color: ZapTokens.signalRose,
                      onPressed: () {
                        controller.clearHistory();
                      },
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: ZapTokens.space16),
            // 3-Column stats row
            Row(
              children: [
                Expanded(
                  child: _ZapStatChip(
                    value: '$totalFiles',
                    label: 'Transfers',
                  ),
                ),
                const SizedBox(width: ZapTokens.space8),
                Expanded(
                  child: _ZapStatChip(
                    value: '${analytics.sentCount}',
                    label: 'Sent',
                  ),
                ),
                const SizedBox(width: ZapTokens.space8),
                Expanded(
                  child: _ZapStatChip(
                    value: totalVolume,
                    label: 'Volume',
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}

class _ZapStatChip extends StatelessWidget {
  final String value;
  final String label;

  const _ZapStatChip({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: ZapTokens.space8,
        horizontal: ZapTokens.space16,
      ),
      decoration: BoxDecoration(
        color: ZapTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(ZapTokens.radiusMd),
        border: Border.all(color: ZapTokens.borderFor(context)),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: ZapTokens.titleLg.copyWith(
              color: ZapTokens.textFor(context),
              fontSize: 16,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: ZapTokens.space2),
          Text(
            label,
            style: ZapTokens.label.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
