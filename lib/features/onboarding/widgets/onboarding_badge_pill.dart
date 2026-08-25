import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';

/// Floating badge pill and emoji stickers matching the reference video style.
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
    final floatY = math.sin((animationProgress + badge.floatPhase) * math.pi * 2) * 5.0;

    // Emoji reaction sticker
    if (badge.label == null && badge.emoji != null) {
      return Transform.translate(
        offset: Offset(0, floatY),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E2035) : Colors.white,
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.12) : Colors.black.withValues(alpha: 0.08),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.14),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Text(
            badge.emoji!,
            style: const TextStyle(fontSize: 22),
          ),
        ),
      );
    }

    // Text & icon badge pill
    return Transform.translate(
      offset: Offset(0, floatY),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E2035) : Colors.white,
          borderRadius: BorderRadius.circular(AppTokens.rFull),
          border: Border.all(
            color: isDark ? Colors.white.withValues(alpha: 0.14) : Colors.black.withValues(alpha: 0.08),
            width: 1.5,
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
                color: isDark ? Colors.white : const Color(0xFF111226),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
