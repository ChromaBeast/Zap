import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_directional_icons.dart';

/// Authentic nearby device discovery mockup inside the hero card.
class OnboardingDiscoveryPreview extends StatelessWidget {
  const OnboardingDiscoveryPreview({
    super.key,
    required this.accentColor,
    required this.progress,
  });

  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final cardSurface = onboardingCardSurface(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Device 1: Primary Target
          _PrimaryDeviceCard(
            cardSurface: cardSurface,
            accentColor: accentColor,
          ),
          const SizedBox(height: 12),
          // Device 2: Secondary Target
          _SecondaryDeviceCard(
            cardSurface: cardSurface,
          ),
        ],
      ),
    );
  }
}

class _PrimaryDeviceCard extends StatelessWidget {
  const _PrimaryDeviceCard({
    required this.cardSurface,
    required this.accentColor,
  });

  final Color cardSurface;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(LucideIcons.laptop, color: accentColor, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppCopy.text('ui1742fd3e'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: const BoxDecoration(
                        color: AppTokens.signalGreen,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                        child: Text(
                      AppCopy.text('ui8d5a8c84'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTokens.mutedTextFor(context),
                      ),
                    )),
                  ],
                ),
              ],
            ),
          ),
          Icon(AppDirectionalIcons.chevronRight,
              size: 20, color: AppTokens.mutedTextFor(context)),
        ],
      ),
    );
  }
}

class _SecondaryDeviceCard extends StatelessWidget {
  const _SecondaryDeviceCard({
    required this.cardSurface,
  });

  final Color cardSurface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: cardSurface.withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTokens.signalPurple.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(LucideIcons.smartphone,
                color: AppTokens.signalPurple, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  AppCopy.text('uif3e05a2c'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: AppTokens.textFor(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppCopy.text('ui5f1c1daf'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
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
