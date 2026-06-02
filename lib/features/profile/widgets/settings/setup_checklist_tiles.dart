import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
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
    final bg = ready ? AppColors.getSurfaceAlt(context) : AppColors.getSurface(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ZapCard(
        color: bg,
        padding: const EdgeInsets.all(AppSpacing.md),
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
            const SizedBox(width: AppSpacing.md),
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
                          style: AppTextStyles.titleMedium.copyWith(
                            color: AppColors.getTextPrimary(context),
                            fontSize: 15,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (isOptional) ...[
                        const SizedBox(width: AppSpacing.xs),
                        const ZapChip(
                          label: 'Optional',
                          isSelected: false,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    subtitle,
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: AppColors.getTextSecondary(context),
                      fontSize: 13,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.md),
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
