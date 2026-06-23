import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/zap_motion.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/zap_avatar.dart';
import 'package:zap/core/widgets/zap_button.dart';

/// Nearby device row with OS badge, signal bars, and action button.
///
/// Props: `name`, `os`, `subtitle`, `signalStrength`, `selected`, `compact`,
/// `onTap`, and `onSend`.
///
/// Example:
/// ```dart
/// ZapDeviceTile(name: 'Pixel', os: 'Android', onSend: send)
/// ```
class ZapDeviceTile extends StatelessWidget {
  final String name;
  final String os;
  final String? subtitle;
  final double signalStrength;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSend;

  const ZapDeviceTile({
    super.key,
    required this.name,
    required this.os,
    this.subtitle,
    this.signalStrength = 1,
    this.selected = false,
    this.compact = false,
    this.onTap,
    this.onSend,
  });

  @override
  Widget build(BuildContext context) {
    final osIcon = _iconForOs(os);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(ZapTokens.radiusLg),
      child: AnimatedContainer(
        duration: ZapMotion.quick,
        curve: ZapMotion.ease,
        padding: EdgeInsets.all(
          compact ? ZapTokens.space8 : ZapTokens.space16,
        ),
        decoration: BoxDecoration(
          color: selected
              ? ZapTokens.signalBlue.withValues(alpha: 0.08)
              : Colors.transparent,
          border: Border(
            left: BorderSide(
              color: selected ? ZapTokens.signalBlue : Colors.transparent,
              width: 3,
            ),
          ),
        ),
        child: Row(
          children: [
            ZapAvatar(size: compact ? 36 : 44, fallbackIcon: osIcon),
            const SizedBox(width: ZapTokens.space16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: ZapTokens.titleMd.copyWith(
                      color: ZapTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: ZapTokens.space4),
                  Wrap(
                    spacing: ZapTokens.space8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _OsBadge(label: os, icon: osIcon),
                      _SignalBars(value: signalStrength),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: ZapTokens.bodyMd.copyWith(
                            color: ZapTokens.mutedTextFor(context),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (onSend != null)
              ZapButton(
                label: 'Send',
                variant: ZapButtonVariant.secondary,
                compact: true,
                onTap: onSend,
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconForOs(String value) {
    final os = value.toLowerCase();
    if (os.contains('windows') || os.contains('mac') || os.contains('linux')) {
      return LucideIcons.monitor;
    }
    if (os.contains('ios') || os.contains('iphone')) {
      return LucideIcons.smartphone;
    }
    if (os.contains('tablet') || os.contains('ipad')) {
      return LucideIcons.tablet;
    }
    return LucideIcons.smartphone;
  }
}

class _OsBadge extends StatelessWidget {
  final String label;
  final IconData icon;

  const _OsBadge({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: ZapTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(ZapTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: ZapTokens.mutedTextFor(context)),
          const SizedBox(width: ZapTokens.space4),
          Text(
            label.toUpperCase(),
            style: ZapTokens.label.copyWith(
              color: ZapTokens.mutedTextFor(context),
              fontSize: 9,
            ),
          ),
        ],
      ),
    );
  }
}

class _SignalBars extends StatelessWidget {
  final double value;

  const _SignalBars({required this.value});

  @override
  Widget build(BuildContext context) {
    final activeBars = (value.clamp(0, 1) * 3).ceil();
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: List.generate(3, (index) {
        final active = index < activeBars;
        return Container(
          width: 3,
          height: 6 + index * 3,
          margin: const EdgeInsets.only(right: 2),
          decoration: BoxDecoration(
            color:
                active ? ZapTokens.signalGreen : ZapTokens.borderFor(context),
            borderRadius: BorderRadius.circular(ZapTokens.radiusFull),
          ),
        );
      }),
    );
  }
}
