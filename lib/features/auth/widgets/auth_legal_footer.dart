import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

/// "By continuing, you accept our Privacy Policy" line under the auth card.
///
/// A [Wrap] rather than a [Row] so the sentence reflows instead of overflowing
/// at large text scales, and the link is a real 44px tap target announced as a
/// link rather than a bare [GestureDetector] around a [Text].
class AuthLegalFooter extends StatelessWidget {
  const AuthLegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.label.copyWith(
      color: AppTokens.mutedTextFor(context),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('By continuing, you accept our', style: muted),
        Semantics(
          link: true,
          child: InkWell(
            onTap: SupportActions.openPrivacyPolicy,
            borderRadius: BorderRadius.circular(AppTokens.r8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space8,
                vertical: AppTokens.space16,
              ),
              child: Text(
                'Privacy Policy',
                style: AppTokens.label.copyWith(
                  color: AppTokens.signalBlue,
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
