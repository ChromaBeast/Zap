import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// AA-safe foreground shade of an onboarding page's signal colour: the strong
/// shade on light surfaces, the bright signal on dark ones.
Color onboardingTone(BuildContext context, Color accent) {
  if (AppTokens.isDark(context)) return accent;
  if (accent == AppTokens.signalPurple) return AppTokens.friendStrong;
  if (accent == AppTokens.signalGreen) return AppTokens.successStrong;
  return AppTokens.primaryDark;
}

/// Tinted fill behind an onboarding preview, from the page's signal colour.
Color onboardingTint(BuildContext context, Color accent) =>
    accent.withValues(alpha: AppTokens.isDark(context) ? 0.16 : 0.13);
