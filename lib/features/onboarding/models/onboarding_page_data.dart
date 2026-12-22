import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

enum OnboardingStepKind { discover, transfer, verified }

class OnboardingBadgeInfo {
  final String? label;
  final IconData? icon;
  final Alignment alignment;
  final double floatPhase;

  const OnboardingBadgeInfo({
    this.label,
    this.icon,
    required this.alignment,
    this.floatPhase = 0.0,
  });
}

class OnboardingPageData {
  final String title;
  final String description;
  final OnboardingStepKind stepKind;
  final Color accent;
  final List<OnboardingBadgeInfo> badges;
  final int stepNumber;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.stepKind,
    required this.accent,
    required this.badges,
    required this.stepNumber,
  });
}

/// Three slides: what Zap does, nearby vs internet, then privacy with the
/// analytics choice and the setup checklist.
List<OnboardingPageData> buildOnboardingData(AppLocalizations? l10n) {
  return [
    _discoverPage(l10n),
    _transferPage(l10n),
    _verifyPage(l10n),
  ];
}

OnboardingPageData _discoverPage(AppLocalizations? l10n) {
  return OnboardingPageData(
    title: PlatformDetector.isWeb
        ? 'Your devices and friends'
        : l10n?.onboardingDiscoverTitle ?? AppCopy.text('uif47caeb8'),
    description: PlatformDetector.isWeb
        ? 'Sign in to find your Zap devices and friends, ready to share over the internet.'
        : l10n?.onboardingDiscoverDescription ?? AppCopy.text('ui4b7508ea'),
    stepKind: OnboardingStepKind.discover,
    accent: AppTokens.signalBlue,
    stepNumber: 1,
    badges: [
      OnboardingBadgeInfo(
        label: AppCopy.text('uiecaa0a37'),
        icon: LucideIcons.zap,
        alignment: Alignment(-1.02, -0.82),
        floatPhase: 0.0,
      ),
      OnboardingBadgeInfo(
        label: PlatformDetector.isWeb
            ? AppCopy.text('uibc3b88aa')
            : AppCopy.text('ui3b47703b'),
        icon: LucideIcons.wifi,
        alignment: Alignment(1.02, -0.62),
        floatPhase: 0.5,
      ),
      OnboardingBadgeInfo(
        label: AppCopy.text('ui91174e97'),
        icon: LucideIcons.monitor_smartphone,
        alignment: Alignment(0.92, 0.82),
        floatPhase: 0.25,
      ),
    ],
  );
}

OnboardingPageData _transferPage(AppLocalizations? l10n) {
  return OnboardingPageData(
    title: PlatformDetector.isWeb
        ? 'Over the internet'
        : l10n?.onboardingTransferTitle ??
            AppCopy.text('onboardingTransferTitle'),
    description: PlatformDetector.isWeb
        ? 'Send files and text directly between your browser and Zap apps. Keep this tab open while sharing.'
        : l10n?.onboardingTransferDescription ??
            AppCopy.text('onboardingTransferDescription'),
    stepKind: OnboardingStepKind.transfer,
    accent: AppTokens.signalBlue,
    stepNumber: 2,
    badges: PlatformDetector.isWeb
        ? [
            OnboardingBadgeInfo(
              label: AppCopy.text('ui9cc40c3b'),
              icon: LucideIcons.cloud_off,
              alignment: Alignment(-1.02, -0.82),
              floatPhase: 0.1,
            ),
            OnboardingBadgeInfo(
              label: AppCopy.text('uibc3b88aa'),
              icon: LucideIcons.globe,
              alignment: Alignment(0.92, 0.82),
              floatPhase: 0.3,
            ),
          ]
        : [
            // Keep these true to the limits in transfer_limits.dart: nearby
            // sends have no size cap; internet sends stop at 2 GB.
            OnboardingBadgeInfo(
              label: AppCopy.text('ui5f618668'),
              icon: LucideIcons.infinity,
              alignment: Alignment(-1.02, -0.82),
              floatPhase: 0.1,
            ),
            OnboardingBadgeInfo(
              label: AppCopy.text('uibc3af3b2'),
              icon: LucideIcons.wifi_off,
              alignment: Alignment(1.02, -0.62),
              floatPhase: 0.6,
            ),
            OnboardingBadgeInfo(
              label: AppCopy.text('uib91101a3'),
              icon: LucideIcons.globe,
              alignment: Alignment(0.92, 0.82),
              floatPhase: 0.3,
            ),
          ],
  );
}

OnboardingPageData _verifyPage(AppLocalizations? l10n) {
  return OnboardingPageData(
    title: l10n?.onboardingVerifyTitle ?? AppCopy.text('uidf37cdd1'),
    description:
        l10n?.onboardingVerifyDescription ?? AppCopy.text('ui4b56bf67'),
    stepKind: OnboardingStepKind.verified,
    accent: AppTokens.signalGreen,
    stepNumber: 3,
    badges: [
      OnboardingBadgeInfo(
        label: AppCopy.text('uia7f835fc'),
        icon: LucideIcons.lock,
        alignment: Alignment(-1.02, -0.82),
        floatPhase: 0.3,
      ),
      OnboardingBadgeInfo(
        label: AppCopy.text('ui15661eb9'),
        icon: LucideIcons.shield,
        alignment: Alignment(1.02, -0.62),
        floatPhase: 0.8,
      ),
      OnboardingBadgeInfo(
        label: AppCopy.text('ui4265a5f2'),
        icon: LucideIcons.link,
        alignment: Alignment(0.92, 0.82),
        floatPhase: 0.1,
      ),
    ],
  );
}
