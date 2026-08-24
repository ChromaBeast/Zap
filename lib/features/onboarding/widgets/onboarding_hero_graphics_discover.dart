import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class DiscoverGraphic extends StatelessWidget {
  const DiscoverGraphic({super.key, required this.accentColor, required this.progress});
  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final wave1 = (progress + 0.0) % 1.0;
    final wave2 = (progress + 0.5) % 1.0;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 70 + wave1 * 60,
          height: 70 + wave1 * 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: (1.0 - wave1) * 0.4),
              width: 1.5,
            ),
          ),
        ),
        Container(
          width: 70 + wave2 * 60,
          height: 70 + wave2 * 60,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: (1.0 - wave2) * 0.4),
              width: 1.5,
            ),
          ),
        ),
        Container(
          width: 68,
          height: 68,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.15),
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: 0.4),
              width: 2,
            ),
          ),
          child: Icon(Icons.phonelink_ring_rounded, size: 32, color: accentColor),
        ),
      ],
    );
  }
}

class FilesGraphic extends StatelessWidget {
  const FilesGraphic({super.key, required this.accentColor, required this.progress});
  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final floatY = math.sin(progress * math.pi * 2) * 4.0;

    return Transform.translate(
      offset: Offset(0, floatY),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Transform.rotate(
            angle: -0.15,
            child: Container(
              width: 82,
              height: 100,
              decoration: BoxDecoration(
                color: AppTokens.signalBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTokens.r16),
                border: Border.all(
                  color: AppTokens.signalBlue.withValues(alpha: 0.4),
                  width: 1.5,
                ),
              ),
              child: const Icon(Icons.movie_creation_outlined, color: AppTokens.signalBlue, size: 28),
            ),
          ),
          Transform.rotate(
            angle: 0.08,
            child: Container(
              width: 86,
              height: 106,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppTokens.r16),
                border: Border.all(
                  color: accentColor.withValues(alpha: 0.5),
                  width: 1.5,
                ),
              ),
              child: Icon(Icons.image_outlined, color: accentColor, size: 36),
            ),
          ),
        ],
      ),
    );
  }
}
