import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_card.dart';
import 'package:zap/core/widgets/app_chip.dart';
import 'package:zap/core/widgets/app_button.dart';

class SetupChecklistTile extends StatelessWidget {
  const SetupChecklistTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.ready,
    required this.onPressed,
    required this.icon,
    required this.iconColor,
    this.isOptional = false,
  });

  final String title;
  final String subtitle;
  final bool ready;
  final IconData icon;
  final Color iconColor;
  final Future<void> Function() onPressed;
  final bool isOptional;

  @override
  Widget build(BuildContext context) {
    final bg =
        ready ? AppTokens.elevatedFor(context) : AppTokens.cardFor(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: AppCard(
        color: bg,
        padding: const EdgeInsets.all(AppTokens.space16),
        child: Row(
          children: [
            // 40 dp tinted circle with icon
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 20,
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            // Name + description
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: AppTokens.titleMd.copyWith(
                            color: AppTokens.textFor(context),
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isOptional) ...[
                        const SizedBox(width: AppTokens.space4),
                        const AppChip(
                          label: 'Optional',
                          isSelected: false,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Text(
                    subtitle,
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.mutedTextFor(context),
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space16),
            // Trailing status
            if (ready)
              const AppChip(
                label: 'Granted',
                isSelected: true,
                icon: Icons.check,
              )
            else
              AppButton(
                label: 'Enable',
                variant: AppButtonVariant.primary,
                compact: true,
                onTap: onPressed,
              ),
          ],
        ),
      ),
    );
  }
}
