import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// Authentic privacy and cryptographic safety verification preview.
class OnboardingSecurityPreview extends StatelessWidget {
  const OnboardingSecurityPreview({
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

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.shield_rounded, color: accentColor, size: 20),
                    const SizedBox(width: 6),
                    Flexible(
                        child: Text(
                      AppCopy.text('uie427b7c'),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppTokens.textFor(context),
                      ),
                    )),
                  ],
                ),
                const SizedBox(height: 10),
                // 6-digit Verification Code chip
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                        color: accentColor.withValues(alpha: 0.25), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                          child: Text(
                        AppCopy.text('ui959e38be'),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppTokens.mutedTextFor(context),
                        ),
                      )),
                      Text(
                        '849 201',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: accentColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  AppCopy.text('uic02ae80'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.mutedTextFor(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
