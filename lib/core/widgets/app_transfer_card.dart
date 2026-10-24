import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_pressable.dart';

class AppTransferCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String name;
  final String meta;
  final bool isOngoing;
  final double? progress;
  final String badge;
  final VoidCallback? onTap;
  final String? semanticLabel;

  const AppTransferCard({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.name,
    required this.meta,
    required this.isOngoing,
    this.progress,
    required this.badge,
    this.onTap,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final badgeBg = isOngoing
        ? AppTokens.signalBlue.withValues(alpha: 0.12)
        : AppTokens.signalGreen.withValues(alpha: 0.12);
    final badgeFg =
        isOngoing ? AppTokens.signalBlue : AppTokens.successStrong;

    final card = Container(
      margin: const EdgeInsets.only(bottom: AppTokens.space8),
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: AppTokens.space12,
      ),
      decoration: BoxDecoration(
        color: AppTokens.elevatedFor(context),
        borderRadius: BorderRadius.circular(AppTokens.r12),
        border:
            Border.all(color: AppTokens.borderFor(context), width: 0.5),
        boxShadow: AppTokens.shadowSm,
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(AppTokens.r8),
            ),
            child: Icon(icon, color: iconColor, size: 16),
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: AppTokens.bodyMd.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppTokens.textFor(context),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: AppTokens.space8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppTokens.space8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius:
                            BorderRadius.circular(AppTokens.rFull),
                      ),
                      child: Text(
                        badge,
                        style: AppTokens.label.copyWith(
                          fontWeight: FontWeight.w700,
                          color: badgeFg,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  meta,
                  style: AppTokens.label.copyWith(
                    color: AppTokens.mutedTextFor(context),
                  ),
                ),
                if (isOngoing && progress != null) ...[
                  const SizedBox(height: AppTokens.space4),
                  ClipRRect(
                    borderRadius:
                        BorderRadius.circular(AppTokens.rFull),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 2,
                      backgroundColor: AppTokens.elevatedFor(context),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppTokens.signalBlue,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );

    if (onTap == null) return card;

    return Semantics(
      button: true,
      label: semanticLabel ?? name,
      child: AppPressable(
        onTap: onTap,
        builder: (context,
            {required hovered, required pressed, required focused}) {
          return AnimatedScale(
            scale: pressed ? 0.97 : 1,
            duration: AppMotion.quick,
            curve: AppMotion.spring,
            child: card,
          );
        },
      ),
    );
  }
}
