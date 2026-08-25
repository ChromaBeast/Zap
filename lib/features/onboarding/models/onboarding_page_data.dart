import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/l10n/app_localizations.dart';

enum OnboardingStepKind { discover, transfer, files, verified }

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

class OnboardingPageTheme {
  final Color bgLight;
  final Color bgDark;
  final Color cardBgLight;
  final Color cardBgDark;
  final Color textLight;
  final Color textDark;
  final Color accent;
  final Color buttonBgLight;
  final Color buttonFgLight;

  const OnboardingPageTheme({
    required this.bgLight,
    required this.bgDark,
    required this.cardBgLight,
    required this.cardBgDark,
    required this.textLight,
    required this.textDark,
    required this.accent,
    required this.buttonBgLight,
    required this.buttonFgLight,
  });
}

class OnboardingPageData {
  final String title;
  final String description;
  final OnboardingStepKind stepKind;
  final OnboardingPageTheme theme;
  final List<OnboardingBadgeInfo> badges;
  final int stepNumber;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.stepKind,
    required this.theme,
    required this.badges,
    required this.stepNumber,
  });
}

List<OnboardingPageData> buildOnboardingData(AppLocalizations? l10n) {
  return [
    // Step 1: Discover (Lavender / Periwinkle theme)
    OnboardingPageData(
      title: l10n?.onboardingDiscoverTitle ?? 'Discover nearby devices',
      description: l10n?.onboardingDiscoverDescription ??
          'Nearby devices appear automatically. No pairing, no passwords—just tap and connect.',
      stepKind: OnboardingStepKind.discover,
      stepNumber: 1,
      theme: const OnboardingPageTheme(
        bgLight: Color(0xFFE4E7FD),
        bgDark: Color(0xFF111224),
        cardBgLight: Color(0xFFF3F5FF),
        cardBgDark: Color(0xFF191B33),
        textLight: Color(0xFF10122B),
        textDark: Color(0xFFF4F6FF),
        accent: AppTokens.signalBlue,
        buttonBgLight: Color(0xFF11122B),
        buttonFgLight: Colors.white,
      ),
      badges: const [
        OnboardingBadgeInfo(
          label: 'Nearby radar',
          icon: Icons.radar_rounded,
          alignment: Alignment(-1.05, -0.85),
          floatPhase: 0.0,
        ),
        OnboardingBadgeInfo(
          label: 'Instant connect',
          icon: Icons.bolt_rounded,
          alignment: Alignment(1.05, -0.65),
          floatPhase: 0.5,
        ),
        OnboardingBadgeInfo(
          label: 'No pairing',
          icon: Icons.touch_app_rounded,
          alignment: Alignment(0.95, 0.85),
          floatPhase: 0.25,
        ),
        OnboardingBadgeInfo(
          emoji: '⚡',
          alignment: Alignment(-0.95, 0.75),
          floatPhase: 0.75,
        ),
      ],
    ),
    // Step 2: Instant Transfer (Fresh Emerald theme)
    OnboardingPageData(
      title: l10n?.onboardingTransferTitle ?? 'Blazing fast transfers',
      description: l10n?.onboardingTransferDescription ??
          'Direct device-to-device streaming delivers max Wi-Fi and hotspot speeds with zero cloud lag.',
      stepKind: OnboardingStepKind.transfer,
      stepNumber: 2,
      theme: const OnboardingPageTheme(
        bgLight: Color(0xFFDCF3E7),
        bgDark: Color(0xFF0F2318),
        cardBgLight: Color(0xFFEEFAF2),
        cardBgDark: Color(0xFF152E20),
        textLight: Color(0xFF0D281A),
        textDark: Color(0xFFEDFAF3),
        accent: AppTokens.signalGreen,
        buttonBgLight: Color(0xFF0F261B),
        buttonFgLight: Colors.white,
      ),
      badges: const [
        OnboardingBadgeInfo(
          label: 'Direct stream',
          icon: Icons.speed_rounded,
          alignment: Alignment(-1.05, -0.85),
          floatPhase: 0.2,
        ),
        OnboardingBadgeInfo(
          label: 'Zero cloud',
          icon: Icons.cloud_off_rounded,
          alignment: Alignment(1.05, -0.65),
          floatPhase: 0.7,
        ),
        OnboardingBadgeInfo(
          label: '100+ MB/s',
          icon: Icons.flash_on_rounded,
          alignment: Alignment(0.95, 0.85),
          floatPhase: 0.4,
        ),
        OnboardingBadgeInfo(
          emoji: '🚀',
          alignment: Alignment(-0.95, 0.75),
          floatPhase: 0.9,
        ),
      ],
    ),
    // Step 3: Any File (Warm Sand / Peach theme)
    OnboardingPageData(
      title: l10n?.onboardingSelectTitle ?? 'Send any file or folder',
      description: l10n?.onboardingSelectDescription ??
          'Photos, 4K videos, full directories, and archives transfer in original uncompressed quality.',
      stepKind: OnboardingStepKind.files,
      stepNumber: 3,
      theme: const OnboardingPageTheme(
        bgLight: Color(0xFFFBF4E8),
        bgDark: Color(0xFF221A15),
        cardBgLight: Color(0xFFFFFBF4),
        cardBgDark: Color(0xFF2E241E),
        textLight: Color(0xFF2B1B12),
        textDark: Color(0xFFFDF7F0),
        accent: AppTokens.signalAmber,
        buttonBgLight: Color(0xFF261912),
        buttonFgLight: Colors.white,
      ),
      badges: const [
        OnboardingBadgeInfo(
          label: 'Original 4K',
          icon: Icons.photo_library_rounded,
          alignment: Alignment(-1.05, -0.85),
          floatPhase: 0.1,
        ),
        OnboardingBadgeInfo(
          label: 'No size limits',
          icon: Icons.all_inclusive_rounded,
          alignment: Alignment(1.05, -0.65),
          floatPhase: 0.6,
        ),
        OnboardingBadgeInfo(
          label: 'Full folders',
          icon: Icons.folder_zip_rounded,
          alignment: Alignment(0.95, 0.85),
          floatPhase: 0.3,
        ),
        OnboardingBadgeInfo(
          emoji: '📁',
          alignment: Alignment(-0.95, 0.75),
          floatPhase: 0.8,
        ),
      ],
    ),
    // Step 4: Verified & Private (Deep Slate Violet theme)
    OnboardingPageData(
      title: l10n?.onboardingVerifyTitle ?? 'Always private & safe',
      description: l10n?.onboardingVerifyDescription ??
          'Direct peer-to-peer verification ensures every file arrives safely, privately, and intact.',
      stepKind: OnboardingStepKind.verified,
      stepNumber: 4,
      theme: const OnboardingPageTheme(
        bgLight: Color(0xFFEBE7FD),
        bgDark: Color(0xFF161429),
        cardBgLight: Color(0xFFF6F4FF),
        cardBgDark: Color(0xFF211E3B),
        textLight: Color(0xFF171333),
        textDark: Color(0xFFF5F3FF),
        accent: AppTokens.signalPurple,
        buttonBgLight: Color(0xFF171333),
        buttonFgLight: Colors.white,
      ),
      badges: const [
        OnboardingBadgeInfo(
          label: 'End-to-end',
          icon: Icons.lock_outline_rounded,
          alignment: Alignment(-1.05, -0.85),
          floatPhase: 0.3,
        ),
        OnboardingBadgeInfo(
          label: '100% Private',
          icon: Icons.shield_outlined,
          alignment: Alignment(1.05, -0.65),
          floatPhase: 0.8,
        ),
        OnboardingBadgeInfo(
          label: 'Verified safe',
          icon: Icons.verified_outlined,
          alignment: Alignment(0.95, 0.85),
          floatPhase: 0.1,
        ),
        OnboardingBadgeInfo(
          emoji: '🛡️',
          alignment: Alignment(-0.95, 0.75),
          floatPhase: 0.6,
        ),
      ],
    ),
  ];
}
