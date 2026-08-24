import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// One tappable text-link treatment shared across auth screens.
///
/// A 44px minimum tap target announced as a button, wrapping rather than
/// overflowing at large text scales. Used directly for inline links such as
/// login's "Forgot password?", and by [AuthFooterLink] for its action half.
class AuthInlineLink extends StatelessWidget {
  const AuthInlineLink({
    super.key,
    required this.label,
    required this.onTap,
    this.color,
  });

  final String label;
  final VoidCallback onTap;

  /// Defaults to [AppTokens.signalBlue].
  final Color? color;

  @override
  Widget build(BuildContext context) {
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
              color: color ?? AppTokens.signalBlue,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }
}
