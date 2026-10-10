import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/utils/asset_directory.dart';

/// Clean brand header for auth screens.
///
/// Displays the Zap logo mark with wordmark, followed by the screen title
/// and descriptive subtitle matching the modern Qareer design style.
class AuthHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool showBrand;

  const AuthHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.showBrand = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBrand) ...[
          _BrandMark(),
          const SizedBox(height: AppTokens.space24),
        ],
        Text(
          title,
          style: AppTokens.displayLg.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTokens.textFor(context),
            letterSpacing: -0.8,
            fontSize: 28,
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        Text(
          subtitle,
          style: AppTokens.body.copyWith(
            color: AppTokens.mutedTextFor(context),
            height: 1.4,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}

class _BrandMark extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppTokens.signalBlue.withValues(alpha: 0.12),
          ),
          padding: const EdgeInsets.all(AppTokens.space4),
          child: Image.asset(
            AssetDirectory.logoTransparent,
            width: 30,
            height: 30,
          ),
        ),
        const SizedBox(width: AppTokens.space12),
        Text(
          AppCopy.text('uife2079dc'),
          style: AppTokens.displayMd.copyWith(
            fontWeight: FontWeight.w800,
            fontSize: 22,
            letterSpacing: -0.5,
            color: AppTokens.textFor(context),
          ),
        ),
      ],
    );
  }
}
