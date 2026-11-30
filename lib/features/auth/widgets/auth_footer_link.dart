import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_inline_link.dart';

/// One footer treatment for every auth screen.
///
/// Replaces three different ones: a zero-padding [TextButton] on login, a ghost
/// [AppButton] on forgot-password, and a [TextButton] carrying an inline
/// [TextStyle] on verify-email. The action is a 48px tap target announced as a
/// button via [AuthInlineLink], and the row wraps instead of overflowing at
/// large text scales.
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

  /// Defaults to [AppTokens.accentFor].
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
        AuthInlineLink(
          label: actionLabel,
          onTap: onTap,
          color: actionColor,
          fontSize: 15,
        ),
      ],
    );
  }
}
