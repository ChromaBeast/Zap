import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

/// Illustrative miniature of the "Verify nearby device" dialog.
///
/// The code shown is a sample, framed inside the comparison step so it is not
/// mistaken for the user's own code. Real codes are generated per nearby
/// pairing session (see offline_nearby_security_dialogs.dart).
class OnboardingSecurityPreview extends StatelessWidget {
  const OnboardingSecurityPreview({
    super.key,
    required this.accentColor,
    required this.progress,
  });

  final Color accentColor;
  final double progress;

  static const _sampleCodeGroups = ['849', '201'];

  @override
  Widget build(BuildContext context) {
    final cardSurface = onboardingCardSurface(context);
    final chipSurface = AppTokens.cardFor(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
            decoration: BoxDecoration(
              color: cardSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(LucideIcons.shield, color: accentColor, size: 18),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        AppCopy.text('ui584b2813'),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppTokens.textFor(context),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  AppCopy.text('ui6199fa64', [AppCopy.text('uif3e05a2c')]),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: AppTokens.mutedTextFor(context),
                  ),
                ),
                const SizedBox(height: 10),
                _VerificationCodeRow(
                  chipSurface: chipSurface,
                ),
                const SizedBox(height: 10),
                _SecurityStatus(
                  chipSurface: chipSurface,
                  accentColor: accentColor,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VerificationCodeRow extends StatelessWidget {
  const _VerificationCodeRow({
    required this.chipSurface,
  });

  final Color chipSurface;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final group in OnboardingSecurityPreview._sampleCodeGroups) ...[
          if (group != OnboardingSecurityPreview._sampleCodeGroups.first)
            const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: chipSurface,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: AppTokens.borderFor(context).withValues(alpha: 0.6),
              ),
            ),
            child: Text(
              group,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
                color: AppTokens.textFor(context),
                fontFeatures: AppTokens.tabularNums,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _SecurityStatus extends StatelessWidget {
  const _SecurityStatus({
    required this.chipSurface,
    required this.accentColor,
  });

  final Color chipSurface;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: accentColor.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(LucideIcons.check, color: accentColor, size: 14),
          const SizedBox(width: 4),
          Text(
            AppCopy.text('uie526e4a9'),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppTokens.textFor(context),
            ),
          ),
        ],
      ),
    );
  }
}
