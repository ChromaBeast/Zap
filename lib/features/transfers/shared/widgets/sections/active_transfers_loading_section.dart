import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

class ActiveTransfersLoadingSection extends StatelessWidget {
  const ActiveTransfersLoadingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardBg = isDark
        ? AppTokens.surfaceDark.withValues(alpha: 0.65)
        : AppTokens.surface.withValues(alpha: 0.85);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
          child: Row(
            children: [
              const Icon(
                LucideIcons.arrow_left_right,
                color: AppTokens.signalBlue,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                AppCopy.text('ui9a76fea7'),
                style: AppTokens.titleMd.copyWith(
                  color: AppTokens.textFor(context),
                  fontWeight: FontWeight.w700,
                ),
              )),
            ],
          ),
        ),
        Column(
          children: List.generate(
            2,
            (index) => Container(
              margin: const EdgeInsets.only(bottom: AppTokens.space12),
              padding: const EdgeInsets.all(AppTokens.space16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.1),
                  width: 1.2,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppTokens.elevatedFor(context),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          height: 12,
                          width: 120,
                          color: AppTokens.elevatedFor(context),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 8,
                          width: 180,
                          color: AppTokens.elevatedFor(context)
                              .withValues(alpha: 0.72),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
