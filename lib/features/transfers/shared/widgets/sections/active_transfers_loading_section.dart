import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';

class ActiveTransfersLoadingSection extends StatelessWidget {
  const ActiveTransfersLoadingSection({super.key});

  @override
  Widget build(BuildContext context) {
    final cardBg = AppTokens.cardFor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: AppTokens.space12),
          child: Row(
            children: [
              Icon(
                LucideIcons.arrow_left_right,
                color: AppTokens.accentFor(context),
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                  child: Text(
                AppCopy.text('ui9a76fea7'),
                style: AppTokens.titleLg.copyWith(
                  color: AppTokens.textFor(context),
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
                borderRadius: BorderRadius.circular(AppTokens.r20),
                border: Border.all(color: AppTokens.subtleBorderFor(context)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppTokens.elevatedFor(context),
                      borderRadius: BorderRadius.circular(AppTokens.r12),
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
