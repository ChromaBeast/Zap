import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';

/// Top bar with centered Brand Pill (inspired by reference video's top pill) and Skip action.
class OnboardingBrandPill extends StatelessWidget {
  const OnboardingBrandPill({
    super.key,
    required this.isLastPage,
    this.textColor,
    required this.onSkip,
  });

  final bool isLastPage;
  final Color? textColor;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);
    final l10n = AppLocalizations.of(context);
    final skipColor = textColor ?? AppTokens.mutedTextFor(context);

    final pillBg = isDark
        ? const Color(0xFF1E1F30).withValues(alpha: 0.95)
        : const Color(0xFF111224).withValues(alpha: 0.95);

    return Padding(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space24, vertical: AppTokens.space12),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Centered Brand Pill
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16, vertical: 7),
            decoration: BoxDecoration(
              color: pillBg,
              borderRadius: BorderRadius.circular(AppTokens.rFull),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.15),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7C900),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Color(0xFFF7C900),
                        blurRadius: 6,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppCopy.text('uife2079dc'),
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Skip Action on right
          Align(
            alignment: Alignment.centerRight,
            child: AnimatedOpacity(
              opacity: isLastPage ? 0.0 : 1.0,
              duration: const Duration(milliseconds: 200),
              child: IgnorePointer(
                ignoring: isLastPage,
                child: GestureDetector(
                  onTap: onSkip,
                  behavior: HitTestBehavior.opaque,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    child: Text(
                      l10n?.onboardingSkip ?? AppCopy.text('uic197c7e2'),
                      style: TextStyle(
                        color: skipColor.withValues(alpha: 0.85),
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
