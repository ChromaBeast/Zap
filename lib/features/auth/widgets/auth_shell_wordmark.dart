import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Clean brand logo + tagline shown above the auth card.
class ZapWordmark extends StatelessWidget {
  const ZapWordmark({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppTokens.isDark(context);

    return Column(
      children: [
        Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTokens.signalBlue.withValues(alpha: 0.12),
            boxShadow: [
              BoxShadow(
                color: AppTokens.signalBlue
                    .withValues(alpha: isDark ? 0.20 : 0.10),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          alignment: Alignment.center,
          child: Image.asset(
            AssetDirectory.logoTransparent,
            width: 52,
            height: 52,
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Text(
          AppCopy.text('uife2079dc'),
          textAlign: TextAlign.center,
          style: AppTokens.displayMd.copyWith(
            fontSize: 32,
            fontWeight: FontWeight.w700,
            color: AppTokens.textFor(context),
            letterSpacing: -1.2,
          ),
        ),
        const SizedBox(height: AppTokens.space4),
        Text(
          AppCopy.text('uid63843d4'),
          textAlign: TextAlign.center,
          style: AppTokens.label.copyWith(
            color: AppTokens.mutedTextFor(context),
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }
}
