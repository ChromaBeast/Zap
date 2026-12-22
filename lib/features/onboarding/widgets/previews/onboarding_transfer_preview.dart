import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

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
    final cardSurface = onboardingCardSurface(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      // Centre loosens the height so the card hugs its content.
      child: Center(
        child: SizedBox(
          width: double.infinity,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top: Speed badge & Protocol
                _PreviewHeader(),
                const SizedBox(height: 12),
                // Progress Bar
                _PreviewProgressBar(
                  accentColor: accentColor,
                ),
                const SizedBox(height: 10),
                // Metrics line
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    Text(
                      AppCopy.text('uibdaa9426'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppTokens.mutedTextFor(context),
                      ),
                    ),
                    Text(
                      AppCopy.text('uife5eef91'),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppTokens.textFor(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewProgressBar extends StatelessWidget {
  const _PreviewProgressBar({
    required this.accentColor,
  });

  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Stack(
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
    );
  }
}

class _PreviewHeader extends StatelessWidget {
  const _PreviewHeader();

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(LucideIcons.zap,
                size: 18, color: AppTokens.signalGreen),
            const SizedBox(width: 4),
            Text(
              AppCopy.text('ui694c5671'),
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
          child: Text(
            AppCopy.text('ui9570ab7e'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTokens.signalGreen,
            ),
          ),
        ),
      ],
    );
  }
}
