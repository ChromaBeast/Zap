import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class AppIncomingParticles extends StatelessWidget {
  const AppIncomingParticles({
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
              boxShadow: AppTokens.glow(color, 10),
            ),
          ),
        ),
      ),
    );
  }
}
