import 'package:flutter/material.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class ZapIncomingParticles extends StatelessWidget {
  const ZapIncomingParticles({
    super.key,
    required this.color,
  });

  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 24,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: List.generate(
          3,
          (index) => Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.7 - index * 0.14),
              shape: BoxShape.circle,
              boxShadow: ZapTokens.glow(color, 10),
            ),
          ),
        ),
      ),
    );
  }
}
