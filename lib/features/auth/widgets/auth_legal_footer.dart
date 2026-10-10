import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

/// "By continuing, you accept our Privacy Policy" legal note.
class AuthLegalFooter extends StatelessWidget {
  const AuthLegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final muted = AppTokens.bodyMd.copyWith(
      color: AppTokens.mutedTextFor(context),
      fontSize: 12,
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(AppCopy.text('ui6f2c7466'), style: muted),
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
                AppCopy.text('ui2526541f'),
                style: AppTokens.bodyMd.copyWith(
                  color: AppTokens.signalBlue,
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
