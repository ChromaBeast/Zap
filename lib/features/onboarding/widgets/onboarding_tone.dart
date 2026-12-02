import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// AA-safe foreground shade of an onboarding page's signal colour: the strong
/// shade on light surfaces, the bright signal on dark ones.
Color onboardingTone(BuildContext context, Color accent) =>
    AppTokens.signalToneFor(context, accent);

/// Card surface inside an onboarding preview: white on light, the card
/// container role on dark and super-dark.
Color onboardingCardSurface(BuildContext context) => AppTokens.isDark(context)
    ? Theme.of(context).colorScheme.surfaceContainer
    : Colors.white;

/// Tinted fill behind an onboarding preview, from the page's signal colour.
Color onboardingTint(BuildContext context, Color accent) =>
    accent.withValues(alpha: AppTokens.isDark(context) ? 0.16 : 0.13);
