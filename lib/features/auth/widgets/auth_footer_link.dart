import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';

/// One footer treatment for every auth screen.
///
/// Replaces three different ones: a zero-padding [TextButton] on login, a ghost
/// [AppButton] on forgot-password, and a [TextButton] carrying an inline
/// [TextStyle] on verify-email. The action is a 44px tap target announced as a
/// button, and the row wraps instead of overflowing at large text scales.
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({
    super.key,
    this.prompt,
    required this.actionLabel,
    required this.onTap,
    this.actionColor,
  });

  /// Optional lead-in, e.g. "Don't have an account?".
  final String? prompt;
  final String actionLabel;
  final VoidCallback onTap;

  /// Defaults to [AppTokens.signalBlue].
  final Color? actionColor;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (prompt != null)
          Text(
            prompt!,
            style: AppTokens.body.copyWith(
              color: AppTokens.mutedTextFor(context),
            ),
          ),
        Semantics(
          button: true,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(AppTokens.r8),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space8,
              ),
              child: Text(
                actionLabel,
                style: AppTokens.body.copyWith(
                  color: actionColor ?? AppTokens.signalBlue,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
