import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';

enum OnboardingStepKind { discover, files, transfer, verified }

class OnboardingBadgeInfo {
  final String? label;
  final IconData? icon;
  final String? emoji;
  final Alignment alignment;
  final double floatOffset;

  const OnboardingBadgeInfo({
    this.label,
    this.icon,
    this.emoji,
    required this.alignment,
    this.floatOffset = 0.0,
  });
}

class OnboardingPageData {
  final String title;
  final String description;
  final Color accent;
  final OnboardingStepKind stepKind;
  final List<OnboardingBadgeInfo> badges;
  final int stepNumber;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.accent,
    required this.stepKind,
    required this.badges,
    required this.stepNumber,
  });
}

List<OnboardingPageData> buildOnboardingData(AppLocalizations? l10n) {
  return [
    OnboardingPageData(
      title: l10n?.onboardingDiscoverTitle ?? 'Discover devices',
      description: l10n?.onboardingDiscoverDescription ??
          'Nearby devices appear instantly. No pairing, no passwords, just tap and connect.',
      accent: AppTokens.signalBlue,
      stepKind: OnboardingStepKind.discover,
      stepNumber: 1,
      badges: const [
        OnboardingBadgeInfo(
          label: 'Nearby peers',
          icon: Icons.radar_rounded,
          alignment: Alignment(-0.95, -0.85),
          floatOffset: 0.0,
        ),
        OnboardingBadgeInfo(
          label: 'No pairing',
          icon: Icons.flash_on_rounded,
          alignment: Alignment(0.95, -0.7),
          floatOffset: 0.5,
        ),
        OnboardingBadgeInfo(
          label: 'Zero setup',
          icon: Icons.check_circle_outline_rounded,
          alignment: Alignment(0.85, 0.85),
          floatOffset: 0.25,
        ),
        OnboardingBadgeInfo(
          emoji: '⚡',
          alignment: Alignment(-0.85, 0.75),
          floatOffset: 0.75,
        ),
      ],
    ),
    OnboardingPageData(
      title: l10n?.onboardingSelectTitle ?? 'Pick any file',
      description: l10n?.onboardingSelectDescription ??
          'Photos, videos, folders, and archives. Share with full quality and zero size limits.',
      accent: AppTokens.signalPurple,
      stepKind: OnboardingStepKind.files,
      stepNumber: 2,
      badges: const [
        OnboardingBadgeInfo(
          label: 'Original quality',
          icon: Icons.photo_library_rounded,
          alignment: Alignment(-0.95, -0.85),
          floatOffset: 0.2,
        ),
        OnboardingBadgeInfo(
          label: 'No size limits',
          icon: Icons.all_inclusive_rounded,
          alignment: Alignment(0.95, -0.7),
          floatOffset: 0.7,
        ),
        OnboardingBadgeInfo(
          label: 'Full folders',
          icon: Icons.folder_zip_rounded,
          alignment: Alignment(0.85, 0.85),
          floatOffset: 0.4,
        ),
        OnboardingBadgeInfo(
          emoji: '📁',
          alignment: Alignment(-0.85, 0.75),
          floatOffset: 0.9,
        ),
      ],
    ),
    OnboardingPageData(
      title: l10n?.onboardingTransferTitle ?? 'Instant transfer',
      description: l10n?.onboardingTransferDescription ??
          'Direct device-to-device speed across Wi-Fi, hotspot, or internet. No cloud storage.',
      accent: AppTokens.signalBlue,
      stepKind: OnboardingStepKind.transfer,
      stepNumber: 3,
      badges: const [
        OnboardingBadgeInfo(
          label: 'Direct stream',
          icon: Icons.bolt_rounded,
          alignment: Alignment(-0.95, -0.85),
          floatOffset: 0.1,
        ),
        OnboardingBadgeInfo(
          label: 'Zero cloud',
          icon: Icons.cloud_off_rounded,
          alignment: Alignment(0.95, -0.7),
          floatOffset: 0.6,
        ),
        OnboardingBadgeInfo(
          label: 'Maximum speed',
          icon: Icons.speed_rounded,
          alignment: Alignment(0.85, 0.85),
          floatOffset: 0.3,
        ),
        OnboardingBadgeInfo(
          emoji: '🚀',
          alignment: Alignment(-0.85, 0.75),
          floatOffset: 0.8,
        ),
      ],
    ),
    OnboardingPageData(
      title: l10n?.onboardingVerifyTitle ?? 'Always private',
      description: l10n?.onboardingVerifyDescription ??
          'Direct peer-to-peer security ensures files arrive safely and privately every time.',
      accent: AppTokens.signalGreen,
      stepKind: OnboardingStepKind.verified,
      stepNumber: 4,
      badges: const [
        OnboardingBadgeInfo(
          label: 'End-to-end',
          icon: Icons.lock_outline_rounded,
          alignment: Alignment(-0.95, -0.85),
          floatOffset: 0.3,
        ),
        OnboardingBadgeInfo(
          label: '100% Private',
          icon: Icons.shield_outlined,
          alignment: Alignment(0.95, -0.7),
          floatOffset: 0.8,
        ),
        OnboardingBadgeInfo(
          label: 'Direct link',
          icon: Icons.link_rounded,
          alignment: Alignment(0.85, 0.85),
          floatOffset: 0.1,
        ),
        OnboardingBadgeInfo(
          emoji: '🛡️',
          alignment: Alignment(-0.85, 0.75),
          floatOffset: 0.6,
        ),
      ],
    ),
  ];
}
