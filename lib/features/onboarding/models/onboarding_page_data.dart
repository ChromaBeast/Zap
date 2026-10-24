import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/shared/utils/platform_detector.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';

enum OnboardingStepKind { discover, files, transfer, verified }

class OnboardingBadgeInfo {
  final String? label;
  final IconData? icon;
  final String? emoji;
  final Alignment alignment;
  final double floatPhase;

  const OnboardingBadgeInfo({
    this.label,
    this.icon,
    this.emoji,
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

List<OnboardingPageData> buildOnboardingData(AppLocalizations? l10n) {
  return [
    OnboardingPageData(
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
          icon: Icons.flash_on_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.0,
        ),
        OnboardingBadgeInfo(
          label: PlatformDetector.isWeb ? 'Online' : AppCopy.text('ui3b47703b'),
          icon: Icons.wifi_rounded,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.5,
        ),
        OnboardingBadgeInfo(
          label: AppCopy.text('ui91174e97'),
          icon: Icons.devices_rounded,
          alignment: Alignment(0.92, 0.82),
          floatPhase: 0.25,
        ),
        OnboardingBadgeInfo(
          emoji: '⚡',
          alignment: Alignment(-0.92, 0.72),
          floatPhase: 0.75,
        ),
      ],
    ),
    OnboardingPageData(
      title: l10n?.onboardingSelectTitle ?? AppCopy.text('ui8da5a8b1'),
      description:
          l10n?.onboardingSelectDescription ?? AppCopy.text('uibe5273e7'),
      stepKind: OnboardingStepKind.files,
      accent: AppTokens.signalPurple,
      stepNumber: 2,
      badges: [
        OnboardingBadgeInfo(
          label: AppCopy.text('ui23b67f3b'),
          icon: Icons.photo_library_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.2,
        ),
        OnboardingBadgeInfo(
          label: AppCopy.text('ui8cd313dd'),
          icon: Icons.all_inclusive_rounded,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.7,
        ),
        OnboardingBadgeInfo(
          label: AppCopy.text('ui2d382b77'),
          icon: Icons.folder_zip_rounded,
          alignment: Alignment(0.92, 0.82),
          floatPhase: 0.4,
        ),
        OnboardingBadgeInfo(
          emoji: '📁',
          alignment: Alignment(-0.92, 0.72),
          floatPhase: 0.9,
        ),
      ],
    ),
    OnboardingPageData(
      title: l10n?.onboardingTransferTitle ?? AppCopy.text('uic6706d3a'),
      description: PlatformDetector.isWeb
          ? 'Send files and text directly between your browser and Zap apps. Keep this tab open while sharing.'
          : l10n?.onboardingTransferDescription ?? AppCopy.text('ui8dca926a'),
      stepKind: OnboardingStepKind.transfer,
      accent: AppTokens.signalBlue,
      stepNumber: 3,
      badges: [
        OnboardingBadgeInfo(
          label: AppCopy.text('uiad890318'),
          icon: Icons.speed_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.1,
        ),
        OnboardingBadgeInfo(
          label: AppCopy.text('ui9cc40c3b'),
          icon: Icons.cloud_off_rounded,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.6,
        ),
        OnboardingBadgeInfo(
          label:
              PlatformDetector.isWeb ? 'Internet' : AppCopy.text('uibc3af3b2'),
          icon: Icons.wifi_off_rounded,
          alignment: Alignment(0.92, 0.82),
          floatPhase: 0.3,
        ),
        OnboardingBadgeInfo(
          emoji: '🚀',
          alignment: Alignment(-0.92, 0.72),
          floatPhase: 0.8,
        ),
      ],
    ),
    OnboardingPageData(
      title: l10n?.onboardingVerifyTitle ?? AppCopy.text('uidf37cdd1'),
      description:
          l10n?.onboardingVerifyDescription ?? AppCopy.text('ui4b56bf67'),
      stepKind: OnboardingStepKind.verified,
      accent: AppTokens.signalGreen,
      stepNumber: 4,
      badges: [
        OnboardingBadgeInfo(
          label: AppCopy.text('uia7f835fc'),
          icon: Icons.lock_outline_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.3,
        ),
        OnboardingBadgeInfo(
          label: AppCopy.text('ui15661eb9'),
          icon: Icons.shield_outlined,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.8,
        ),
        OnboardingBadgeInfo(
          label: AppCopy.text('ui4265a5f2'),
          icon: Icons.link_rounded,
          alignment: Alignment(0.92, 0.82),
          floatPhase: 0.1,
        ),
        OnboardingBadgeInfo(
          emoji: '🛡️',
          alignment: Alignment(-0.92, 0.72),
          floatPhase: 0.6,
        ),
      ],
    ),
  ];
}
