import 'package:flutter/material.dart';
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
      title: l10n?.onboardingDiscoverTitle ?? 'Find nearby devices instantly',
      description: l10n?.onboardingDiscoverDescription ??
          'Devices on your local Wi-Fi or hotspot appear right away. No pairing codes, no friction.',
      stepKind: OnboardingStepKind.discover,
      accent: AppTokens.signalBlue,
      stepNumber: 1,
      badges: const [
        OnboardingBadgeInfo(
          label: 'No pairing needed',
          icon: Icons.flash_on_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.0,
        ),
        OnboardingBadgeInfo(
          label: 'Local Wi-Fi & Hotspot',
          icon: Icons.wifi_rounded,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.5,
        ),
        OnboardingBadgeInfo(
          label: 'Android & Windows',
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
      title: l10n?.onboardingSelectTitle ?? 'Send anything, uncompressed',
      description: l10n?.onboardingSelectDescription ??
          'Raw photos, 4K videos, full folders, and large archives. Everything arrives bit-for-bit identical.',
      stepKind: OnboardingStepKind.files,
      accent: AppTokens.signalPurple,
      stepNumber: 2,
      badges: const [
        OnboardingBadgeInfo(
          label: 'Original 4K & RAW',
          icon: Icons.photo_library_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.2,
        ),
        OnboardingBadgeInfo(
          label: 'No size limits',
          icon: Icons.all_inclusive_rounded,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.7,
        ),
        OnboardingBadgeInfo(
          label: 'Full directories',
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
      title: l10n?.onboardingTransferTitle ?? 'Max speed, zero cloud detour',
      description: l10n?.onboardingTransferDescription ??
          'Files stream directly from device to device at full local bandwidth. Nothing touches a cloud server.',
      stepKind: OnboardingStepKind.transfer,
      accent: AppTokens.signalBlue,
      stepNumber: 3,
      badges: const [
        OnboardingBadgeInfo(
          label: 'Up to 100+ MB/s',
          icon: Icons.speed_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.1,
        ),
        OnboardingBadgeInfo(
          label: 'Zero cloud storage',
          icon: Icons.cloud_off_rounded,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.6,
        ),
        OnboardingBadgeInfo(
          label: 'Works offline',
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
      title: l10n?.onboardingVerifyTitle ?? 'Private by design',
      description: l10n?.onboardingVerifyDescription ??
          'Direct peer-to-peer connection with cryptographic verification. Your transfers never leave your room.',
      stepKind: OnboardingStepKind.verified,
      accent: AppTokens.signalGreen,
      stepNumber: 4,
      badges: const [
        OnboardingBadgeInfo(
          label: 'End-to-end verified',
          icon: Icons.lock_outline_rounded,
          alignment: Alignment(-1.02, -0.82),
          floatPhase: 0.3,
        ),
        OnboardingBadgeInfo(
          label: '100% On-device',
          icon: Icons.shield_outlined,
          alignment: Alignment(1.02, -0.62),
          floatPhase: 0.8,
        ),
        OnboardingBadgeInfo(
          label: 'Direct P2P link',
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
