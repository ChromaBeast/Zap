import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Authentic live transfer speed & progress mockup inside the hero card.
class OnboardingTransferPreview extends StatelessWidget {
  const OnboardingTransferPreview({
    super.key,
    required this.accentColor,
    required this.progress,
  });

  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final cardSurface = isDark ? const Color(0xFF1E1D1A) : Colors.white;
    final cardBorder = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.06);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: cardBorder, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.05),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top: Speed badge & Protocol
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.bolt_rounded, size: 18, color: AppTokens.signalGreen),
                    const SizedBox(width: 4),
                    Text(
                      '58 MB/s',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                        color: AppTokens.textFor(context),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTokens.signalGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(AppTokens.rFull),
                  ),
                  child: const Text(
                    'Direct P2P',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTokens.signalGreen,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // Progress Bar
            Stack(
              children: [
                Container(
                  height: 8,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(AppTokens.rFull),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: 0.72,
                  child: Container(
                    height: 8,
                    decoration: BoxDecoration(
                      color: accentColor,
                      borderRadius: BorderRadius.circular(AppTokens.rFull),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Metrics line
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '3.2 GB of 4.5 GB',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.mutedTextFor(context),
                  ),
                ),
                Text(
                  '18s remaining',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTokens.textFor(context),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
