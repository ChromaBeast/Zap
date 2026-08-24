import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class TransferGraphic extends StatelessWidget {
  const TransferGraphic({super.key, required this.accentColor, required this.progress});
  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppTokens.r16),
            border: Border.all(color: accentColor.withValues(alpha: 0.3), width: 1.5),
          ),
          child: Icon(Icons.smartphone_rounded, color: accentColor, size: 28),
        ),
        const SizedBox(width: 12),
        Icon(Icons.swap_horiz_rounded, color: accentColor, size: 36),
        const SizedBox(width: 12),
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(AppTokens.r16),
            border: Border.all(color: accentColor.withValues(alpha: 0.3), width: 1.5),
          ),
          child: Icon(Icons.laptop_mac_rounded, color: accentColor, size: 28),
        ),
      ],
    );
  }
}

class VerifiedGraphic extends StatelessWidget {
  const VerifiedGraphic({super.key, required this.accentColor, required this.progress});
  final Color accentColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 90,
          height: 90,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: accentColor.withValues(alpha: 0.2),
            shape: BoxShape.circle,
            border: Border.all(
              color: accentColor.withValues(alpha: 0.6),
              width: 2,
            ),
          ),
          child: Icon(Icons.verified_user_rounded, color: accentColor, size: 36),
        ),
      ],
    );
  }
}
