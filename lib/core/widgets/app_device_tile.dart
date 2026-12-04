import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_button.dart';

/// Nearby device row with OS badge, signal bars, and action button.
///
/// Props: `name`, `os`, `subtitle`, `signalStrength`, `selected`, `compact`,
/// `onTap`, and `onSend`.
///
/// Example:
/// ```dart
/// AppDeviceTile(name: 'Pixel', os: 'Android', onSend: send)
/// ```
class AppDeviceTile extends StatelessWidget {
  final String name;
  final String os;
  final String? subtitle;
  final double signalStrength;
  final bool selected;
  final bool compact;
  final VoidCallback? onTap;
  final VoidCallback? onSend;

  const AppDeviceTile({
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
      borderRadius: BorderRadius.circular(AppTokens.r16),
      child: AnimatedContainer(
        duration: AppMotion.quick,
        curve: AppMotion.ease,
        padding: EdgeInsets.all(
          compact ? AppTokens.space8 : AppTokens.space16,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppTokens.signalBlue
                  .withValues(alpha: AppTokens.isDark(context) ? 0.16 : 0.1)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTokens.r16),
        ),
        child: Row(
          children: [
            Container(
              width: compact ? 40 : 48,
              height: compact ? 40 : 48,
              decoration: BoxDecoration(
                color: AppTokens.elevatedFor(context),
                borderRadius: BorderRadius.circular(AppTokens.r12),
              ),
              child: Icon(osIcon,
                  size: compact ? 20 : 24, color: AppTokens.textFor(context)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Wrap(
                    spacing: AppTokens.space8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _OsBadge(label: os, icon: osIcon),
                      _SignalBars(value: signalStrength),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: AppTokens.bodyMd.copyWith(
                            color: AppTokens.mutedTextFor(context),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            if (onSend != null)
              AppButton(
                label: AppCopy.text('uif28e14cf'),
                variant: AppButtonVariant.secondary,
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
        color: AppTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(AppTokens.radiusFull),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 10, color: AppTokens.mutedTextFor(context)),
          const SizedBox(width: AppTokens.space4),
          Text(
            label.toUpperCase(),
            style: AppTokens.label.copyWith(
              color: AppTokens.mutedTextFor(context),
              fontSize: 12,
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
          margin: const EdgeInsetsDirectional.only(end: 2),
          decoration: BoxDecoration(
            color: active
                ? AppTokens.successFor(context)
                : AppTokens.borderFor(context),
            borderRadius: BorderRadius.circular(AppTokens.radiusFull),
          ),
        );
      }),
    );
  }
}
