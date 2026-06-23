import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_chip.dart';
import 'package:zap/core/widgets/zap_radar_pulse.dart';
import '../zap_device_card.dart';
import 'zap_incoming_particles.dart';

class ZapDeviceCardContent extends StatelessWidget {
  const ZapDeviceCardContent({
    super.key,
    required this.name,
    required this.type,
    required this.signalStrength,
    required this.distance,
    required this.availability,
    required this.avatarImageUrl,
    required this.avatarInitials,
    required this.fallbackIcon,
    required this.state,
    required this.onSendTap,
  });

  final String name;
  final String type;
  final double signalStrength;
  final String? distance;
  final String availability;
  final String? avatarImageUrl;
  final String? avatarInitials;
  final IconData fallbackIcon;
  final ZapDeviceCardState state;
  final VoidCallback? onSendTap;

  @override
  Widget build(BuildContext context) {
    final receiving = state == ZapDeviceCardState.receiving;
    final selected = state == ZapDeviceCardState.selected;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ZapAvatar(
              imageUrl: avatarImageUrl,
              initials: avatarInitials,
              size: 52,
              fallbackIcon: fallbackIcon,
            ),
            const Spacer(),
            if (state == ZapDeviceCardState.discovering)
              const ZapRadarPulse(active: true, ringCount: 2, size: 36)
            else if (receiving)
              ZapIncomingParticles(color: ZapTokens.signalGreen),
          ],
        ),
        const SizedBox(height: ZapTokens.space12),
        Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: ZapTokens.titleMd.copyWith(
            color: ZapTokens.textFor(context),
            fontSize: 14,
          ),
        ),
        const SizedBox(height: ZapTokens.space4),
        Row(
          children: [
            Expanded(
              child: Text(
                distance ?? 'Nearby',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZapTokens.label.copyWith(
                  color: ZapTokens.mutedTextFor(context),
                ),
              ),
            ),
            Icon(
              LucideIcons.signal,
              size: 13,
              color: ZapTokens.signalBlue.withValues(
                alpha: signalStrength.clamp(0.22, 1.0),
              ),
            ),
            const SizedBox(width: ZapTokens.space4),
            Text(
              '${(signalStrength * 100).clamp(0, 100).toInt()}%',
              style: ZapTokens.label.copyWith(
                color: ZapTokens.mutedTextFor(context),
                fontSize: 10,
              ),
            ),
          ],
        ),
        const SizedBox(height: ZapTokens.space8),
        Row(
          children: [
            ZapChip(label: type.toUpperCase(), isSelected: selected),
            const SizedBox(width: ZapTokens.space4),
            Expanded(
              child: Text(
                availability,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: ZapTokens.label.copyWith(
                  color: receiving
                      ? ZapTokens.signalGreen
                      : ZapTokens.mutedTextFor(context),
                ),
              ),
            ),
          ],
        ),
        if (onSendTap != null) ...[
          const SizedBox(height: ZapTokens.space8),
          Align(
            alignment: Alignment.centerRight,
            child: Material(
              color: ZapTokens.signalBlue,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onSendTap,
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(ZapTokens.space8),
                  child: Icon(LucideIcons.send, size: 17, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

IconData deviceIconFor(String type) {
  switch (type.toLowerCase()) {
    case 'laptop':
    case 'desktop':
    case 'computer':
      return LucideIcons.laptop;
    case 'tablet':
    case 'ipad':
      return LucideIcons.tablet;
    default:
      return LucideIcons.smartphone;
  }
}

String stateLabel(ZapDeviceCardState state) {
  return switch (state) {
    ZapDeviceCardState.discovering => 'Discovering',
    ZapDeviceCardState.available => 'Available',
    ZapDeviceCardState.selected => 'Selected',
    ZapDeviceCardState.receiving => 'Receiving',
  };
}
