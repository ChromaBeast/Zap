import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// One tappable text-link treatment shared across auth screens.
class AuthInlineLink extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  final Color? color;
  final double fontSize;

  const AuthInlineLink({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
    this.fontSize = 13.5,
  });

  @override
  Widget build(BuildContext context) {
    const purpleColor = Color(0xFF6E56CF);

    return Semantics(
      button: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.r8),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.space4,
            vertical: AppTokens.space4,
          ),
          child: Text(
            label,
            style: AppTokens.bodyMd.copyWith(
              color: color ?? purpleColor,
              fontWeight: FontWeight.w700,
              fontSize: fontSize,
            ),
          ),
        ),
      ),
    );
  }
}
