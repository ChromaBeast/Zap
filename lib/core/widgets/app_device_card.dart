import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

class AppDeviceCard extends StatelessWidget {
  final String name;
  final String meta;
  final IconData deviceIcon;
  final bool isReady;
  final VoidCallback? onTap;

  const AppDeviceCard({
    super.key,
    required this.name,
    required this.meta,
    required this.deviceIcon,
    required this.isReady,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dotColor = isReady ? AppTokens.signalGreen : AppTokens.signalAmber;

    Widget surface({
      required bool hovered,
      required bool pressed,
      required bool focused,
    }) {
      return AnimatedScale(
        scale: pressed ? 0.98 : 1,
        duration: AppMotion.hoverDuration,
        curve: AppMotion.ease,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerLow,
            borderRadius: BorderRadius.circular(AppTokens.r10),
            border: Border.all(
              color: focused
                  ? AppTokens.signalBlue.withValues(alpha: 0.7)
                  : hovered
                      ? cs.outlineVariant
                      : cs.outlineVariant.withValues(alpha: 0.6),
              width: focused ? 1.2 : 0.5,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration:
                    BoxDecoration(color: dotColor, shape: BoxShape.circle),
              ),
              const SizedBox(width: 10),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: cs.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppTokens.r8),
                  border: Border.all(color: cs.outlineVariant, width: 0.5),
                ),
                child: Icon(deviceIcon, size: 17, color: cs.onSurfaceVariant),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.bodyMd.copyWith(
                        fontWeight: FontWeight.w600,
                        color: cs.onSurface,
                      ),
                    ),
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTokens.label.copyWith(
                        color: cs.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 18, color: cs.onSurfaceVariant),
            ],
          ),
        ),
      );
    }

    if (onTap == null) {
      return surface(hovered: false, pressed: false, focused: false);
    }

    return AppPressable(
      onTap: onTap,
      builder:
          (context, {required hovered, required pressed, required focused}) {
        return surface(hovered: hovered, pressed: pressed, focused: focused);
      },
    );
  }
}
