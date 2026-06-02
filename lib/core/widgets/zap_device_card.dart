import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_chip.dart';

class ZapDeviceCard extends StatelessWidget {
  final String name;
  final String type; // phone, laptop, tablet
  final double signalStrength; // 0.0 to 1.0
  final String? avatarImageUrl;
  final String? avatarInitials;
  final VoidCallback? onTap;
  final VoidCallback? onSendTap;

  const ZapDeviceCard({
    super.key,
    required this.name,
    required this.type,
    this.signalStrength = 1.0,
    this.avatarImageUrl,
    this.avatarInitials,
    this.onTap,
    this.onSendTap,
  });

  @override
  Widget build(BuildContext context) {
    IconData deviceIcon;
    switch (type.toLowerCase()) {
      case 'laptop':
      case 'desktop':
      case 'computer':
        deviceIcon = LucideIcons.laptop;
        break;
      case 'tablet':
      case 'ipad':
        deviceIcon = LucideIcons.tablet;
        break;
      default:
        deviceIcon = LucideIcons.smartphone;
    }

    final Widget cardContent = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Signal strength indicator
        Align(
          alignment: Alignment.topRight,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                LucideIcons.signal,
                size: 12,
                color: AppColors.primary.withValues(alpha: signalStrength),
              ),
              const SizedBox(width: 2),
              Text(
                '${(signalStrength * 100).toInt()}%',
                style: AppTextStyles.labelSmall.copyWith(fontSize: 9),
              ),
            ],
          ),
        ),
        ZapAvatar(
          imageUrl: avatarImageUrl,
          initials: avatarInitials,
          size: 48,
          fallbackIcon: deviceIcon,
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: AppTextStyles.titleMedium.copyWith(fontSize: 14),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        ZapChip(
          label: type.toUpperCase(),
          isSelected: false,
        ),
        if (onSendTap != null) ...[
          const SizedBox(height: AppSpacing.sm),
          Material(
            color: AppColors.primary,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSendTap,
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(AppSpacing.sm),
                child: Icon(
                  LucideIcons.send,
                  size: 16,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ],
    );

    return Container(
      width: 130,
      margin: const EdgeInsets.only(right: AppSpacing.md),
      child: ZapCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: cardContent,
      ),
    );
  }
}
