import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/profile/utils/support_actions.dart';

/// "By continuing, you accept our Privacy Policy" legal note.
class AuthLegalFooter extends StatelessWidget {
  const AuthLegalFooter({super.key});

  @override
  Widget build(BuildContext context) {
    final style = AppTokens.bodyMd.copyWith(
      fontSize: 12,
      fontWeight: FontWeight.w500,
      color: AppTokens.mutedTextFor(context),
    );

    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(AppCopy.text('ui6f2c7466'), style: style),
        Semantics(
          link: true,
          child: InkWell(
            onTap: SupportActions.openPrivacyPolicy,
            borderRadius: BorderRadius.circular(AppTokens.r8),
            child: Padding(
              padding: const EdgeInsets.all(AppTokens.space4),
              child: Text(
                AppCopy.text('ui2526541f'),
                style: style.copyWith(color: AppTokens.accentFor(context)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
