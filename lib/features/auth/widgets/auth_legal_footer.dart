import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

/// "By continuing, you accept our Privacy Policy" legal note.
class AuthLegalFooter extends StatelessWidget {
  const AuthLegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    const purpleColor = Color(0xFF6E56CF);
    final muted = AppTokens.bodyMd.copyWith(
      color: AppTokens.mutedTextFor(context),
      fontSize: 12,
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('By continuing, you agree and accept our ', style: muted),
        Semantics(
          link: true,
          child: InkWell(
            onTap: SupportActions.openPrivacyPolicy,
            borderRadius: BorderRadius.circular(AppTokens.r8),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space4,
                vertical: AppTokens.space4,
              ),
              child: Text(
                'Privacy Policy',
                style: AppTokens.bodyMd.copyWith(
                  color: purpleColor,
                  fontWeight: FontWeight.w700,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
