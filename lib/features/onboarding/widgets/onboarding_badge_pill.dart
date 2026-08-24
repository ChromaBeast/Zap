import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';

/// Floating badge pill or emoji bubble inspired by modern onboarding designs.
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
    final floatY = math.sin((animationProgress + badge.floatOffset) * math.pi * 2) * 5.0;

    // Render emoji bubble if no text label
    if (badge.label == null && badge.emoji != null) {
      return Transform.translate(
        offset: Offset(0, floatY),
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E28) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            badge.emoji!,
            style: const TextStyle(fontSize: 18),
          ),
        ),
      );
    }

    // Render text & icon pill
    return Transform.translate(
      offset: Offset(0, floatY),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E1E28).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.95),
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08),
            width: 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.08),
              blurRadius: 14,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (badge.icon != null) ...[
              Icon(badge.icon, size: 15, color: accentColor),
              const SizedBox(width: 6),
            ],
            Text(
              badge.label ?? '',
              style: AppTokens.label.copyWith(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                color: AppTokens.textFor(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
