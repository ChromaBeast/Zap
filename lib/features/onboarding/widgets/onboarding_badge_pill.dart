import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_motion.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';

/// Floating label pill shown around the onboarding hero card.
class OnboardingBadgePill extends StatelessWidget {
  const OnboardingBadgePill({
    super.key,
    required this.badge,
    required this.accentColor,
    required this.animationProgress,
  });

  final OnboardingBadgeInfo badge;
  final Color accentColor;
  final double animationProgress;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final floatY = AppMotion.isReduced(context)
        ? 0.0
        : math.sin((animationProgress + badge.floatPhase) * math.pi * 2) * 5.0;

    return Transform.translate(
      offset: Offset(0, floatY),
      child: Container(
        padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space12, vertical: 8),
        decoration: BoxDecoration(
          color: AppTokens.cardFor(context),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.14)
                : Colors.black.withValues(alpha: 0.08),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge.icon != null) ...[
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                ),
                child: Icon(badge.icon, size: 14, color: accentColor),
              ),
              const SizedBox(width: 7),
            ],
            Text(
              badge.label ?? '',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 12,
                letterSpacing: -0.2,
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
