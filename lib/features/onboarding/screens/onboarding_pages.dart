import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'onboarding_painter.dart';

/// Content for the four onboarding pages, localized with the previous hardcoded
/// English kept as the fallback.
///
/// Titles no longer carry a baked-in newline. At hero size they wrap on their
/// own, and a hardcoded break lands in the wrong place at other text scales and
/// in `hi`, where the words are different lengths entirely.
///
/// Accent policy: the first three steps stay on brand blue and only the closing
/// "verified" page shifts to green, which is the app's success colour. The
/// earlier set spent amber on steps 1 and 2 as decoration, and amber is the
/// warning colour everywhere else in Zap.
List<OnboardingPageData> buildOnboardingPages(AppLocalizations? l10n) {
  return [
    OnboardingPageData(
      title: l10n?.onboardingDiscoverTitle ?? 'Discover devices',
      description: l10n?.onboardingDiscoverDescription ??
          'Nearby devices show up in an instant. No pairing, no passwords, '
              'just tap and go.',
      color: AppTokens.signalBlue,
      accent: AppTokens.signalBlue,
      painter: OnboardingIllustrationKind.radar,
      stepNumber: 1,
    ),
    OnboardingPageData(
      title: l10n?.onboardingSelectTitle ?? 'Pick your files',
      description: l10n?.onboardingSelectDescription ??
          'Photos, videos, documents. Stack them up and send the whole set '
              'at once.',
      color: AppTokens.signalBlue,
      accent: AppTokens.signalBlue,
      painter: OnboardingIllustrationKind.fileStack,
      stepNumber: 2,
    ),
    OnboardingPageData(
      title: l10n?.onboardingTransferTitle ?? 'Instant transfer',
      description: l10n?.onboardingTransferDescription ??
          'Watch files move across the room in real time. No cloud, '
              'no waiting.',
      color: AppTokens.signalBlue,
      accent: AppTokens.signalBlue,
      painter: OnboardingIllustrationKind.transfer,
      stepNumber: 3,
    ),
    OnboardingPageData(
      title: l10n?.onboardingVerifyTitle ?? 'Always verified',
      description: l10n?.onboardingVerifyDescription ??
          'Every transfer is cryptographically verified, so files arrive '
              'exactly as they were sent.',
      color: AppTokens.signalBlue,
      accent: AppTokens.signalGreen,
      painter: OnboardingIllustrationKind.proof,
      stepNumber: 4,
    ),
  ];
}

/// Progress tag above each page title.
///
/// The count comes from the page list rather than a literal 4, and there is no
/// `.toUpperCase()`: it is meaningless in Devanagari and Zap already ships `hi`.
String onboardingStepLabel(
  AppLocalizations? l10n, {
  required int step,
  required int total,
}) {
  return l10n?.onboardingStepLabel(step, total) ?? 'Step $step of $total';
}
