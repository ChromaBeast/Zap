import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:zap/core/theme/zap_tokens.dart';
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
                color: ZapTokens.signalBlue.withValues(alpha: signalStrength),
              ),
              const SizedBox(width: ZapTokens.space2),
              Text(
                '${(signalStrength * 100).toInt()}%',
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                  fontSize: 9,
                ),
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
        const SizedBox(height: ZapTokens.space8),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ZapTokens.titleMd.copyWith(
            color: ZapTokens.textFor(context),
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: ZapTokens.space4),
        ZapChip(
          label: type.toUpperCase(),
          isSelected: false,
        ),
        if (onSendTap != null) ...[
          const SizedBox(height: ZapTokens.space8),
          Material(
            color: ZapTokens.signalBlue,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: onSendTap,
              customBorder: const CircleBorder(),
              child: const Padding(
                padding: EdgeInsets.all(ZapTokens.space8),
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
      margin: const EdgeInsets.only(right: ZapTokens.space16),
      child: ZapCard(
        onTap: onTap,
        padding: const EdgeInsets.all(ZapTokens.space8),
        child: cardContent,
      ),
    );
  }
}
