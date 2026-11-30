import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/onboarding/models/onboarding_page_data.dart';
import 'package:zap/features/onboarding/widgets/onboarding_tone.dart';

/// One feature chip under the onboarding preview.
class OnboardingBadgePill extends StatelessWidget {
  const OnboardingBadgePill({
    super.key,
    required this.badge,
    required this.accentColor,
  });

  final OnboardingBadgeInfo badge;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppTokens.elevatedSurfaceFor(context),
        borderRadius: BorderRadius.circular(AppTokens.rFull),
        border: Border.all(color: AppTokens.subtleBorderFor(context)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (badge.icon != null) ...[
            Icon(badge.icon,
                size: 14, color: onboardingTone(context, accentColor)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              badge.label ?? '',
              style: AppTokens.bodyMd.copyWith(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: AppTokens.textFor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Wrapping row of the page's feature chips, centred on phones.
class OnboardingBadgeRow extends StatelessWidget {
  const OnboardingBadgeRow({
    super.key,
    required this.data,
    this.alignment = WrapAlignment.center,
  });

  final OnboardingPageData data;
  final WrapAlignment alignment;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: alignment,
      spacing: AppTokens.space8,
      runSpacing: AppTokens.space8,
      children: [
        for (final badge in data.badges)
          OnboardingBadgePill(badge: badge, accentColor: data.accent),
      ],
    );
  }
}
