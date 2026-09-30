import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

class SettingsHairlineDivider extends StatelessWidget {
  const SettingsHairlineDivider({super.key});

  @override
  Widget build(BuildContext context) => Container(
        height: 1,
        margin: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        color: AppTokens.inkTertiary.withValues(alpha: 0.2),
      );
}
