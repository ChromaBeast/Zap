import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_button.dart';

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
        ready ? ZapTokens.elevatedFor(context) : ZapTokens.cardFor(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: ZapTokens.space8),
      child: ZapCard(
        color: bg,
        padding: const EdgeInsets.all(ZapTokens.space16),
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
            const SizedBox(width: ZapTokens.space16),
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
                          style: ZapTokens.titleMd.copyWith(
                            color: ZapTokens.textFor(context),
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isOptional) ...[
                        const SizedBox(width: ZapTokens.space4),
                        const ZapChip(
                          label: 'Optional',
                          isSelected: false,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: ZapTokens.space4),
                  Text(
                    subtitle,
                    style: ZapTokens.bodyMd.copyWith(
                      color: ZapTokens.mutedTextFor(context),
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: ZapTokens.space16),
            // Trailing status
            if (ready)
              const ZapChip(
                label: 'Granted',
                isSelected: true,
                icon: Icons.check,
              )
            else
              ZapButton(
                label: 'Enable',
                variant: ZapButtonVariant.primary,
                compact: true,
                onTap: onPressed,
              ),
          ],
        ),
      ),
    );
  }
}
