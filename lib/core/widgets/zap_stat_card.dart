import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'zap_card.dart';

class ZapStatCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData? icon;
  final Color? color;

  const ZapStatCard({
    super.key,
    required this.value,
    required this.label,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    final activeColor = color ?? ZapTokens.signalBlue;
    final column = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, color: activeColor, size: 24),
          const SizedBox(height: ZapTokens.space8),
        ],
        Text(
          value,
          style: ZapTokens.displayLg.copyWith(
            color: activeColor,
          ),
        ),
        const SizedBox(height: ZapTokens.space4),
        Text(
          label.toUpperCase(),
          style: ZapTokens.label.copyWith(
            color: ZapTokens.mutedTextFor(context),
          ),
        ),
      ],
    );

    if (color == null) return column;

    return ZapCard(
      glow: color,
      padding: const EdgeInsets.symmetric(
        horizontal: ZapTokens.space12,
        vertical: ZapTokens.space16,
      ),
      child: column,
    );
  }
}


