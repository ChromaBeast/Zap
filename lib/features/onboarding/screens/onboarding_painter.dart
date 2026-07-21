import 'package:flutter/material.dart';
import 'onboarding_painter_radar.dart';
import 'onboarding_painter_transfer.dart';
import 'onboarding_painter_file_stack.dart';
import 'onboarding_painter_proof.dart';

enum OnboardingIllustrationKind { radar, fileStack, transfer, proof }

class OnboardingPageData {
  final String title;
  final String description;
  final Color color;
  final Color accent;
  final OnboardingIllustrationKind painter;
  final int stepNumber;

  const OnboardingPageData({
    required this.title,
    required this.description,
    required this.color,
    required this.accent,
    required this.painter,
    required this.stepNumber,
  });
}

class OnboardingPainter extends CustomPainter {
  final double progress;
  final OnboardingPageData data;
  final Color textColor;
  final Color mutedTextColor;
  final bool isDark;

  const OnboardingPainter({
    required this.progress,
    required this.data,
    required this.textColor,
    required this.mutedTextColor,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    switch (data.painter) {
      case OnboardingIllustrationKind.radar:
        paintRadarIllustration(
          canvas: canvas,
          size: size,
          progress: progress,
          data: data,
          textColor: textColor,
          mutedTextColor: mutedTextColor,
        );
        break;
      case OnboardingIllustrationKind.fileStack:
        paintFileStackIllustration(
          canvas: canvas,
          size: size,
          progress: progress,
          data: data,
          mutedTextColor: mutedTextColor,
          isDark: isDark,
        );
        break;
      case OnboardingIllustrationKind.transfer:
        paintTransferIllustration(
          canvas: canvas,
          size: size,
          progress: progress,
          data: data,
          mutedTextColor: mutedTextColor,
          isDark: isDark,
        );
        break;
      case OnboardingIllustrationKind.proof:
        paintProofIllustration(
          canvas: canvas,
          size: size,
          progress: progress,
          data: data,
          mutedTextColor: mutedTextColor,
          isDark: isDark,
        );
        break;
    }
  }

  @override
  bool shouldRepaint(covariant OnboardingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.data != data ||
      oldDelegate.textColor != textColor ||
      oldDelegate.mutedTextColor != mutedTextColor ||
      oldDelegate.isDark != isDark;
}
