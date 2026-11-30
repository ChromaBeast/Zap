import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_checkbox.dart';

class SignupActions extends StatelessWidget {
  const SignupActions({
    super.key,
    required this.agreeTerms,
    required this.onAgreeTermsChanged,
    required this.isLoading,
    required this.canSubmit,
    required this.onSubmit,
  });

  final bool agreeTerms;
  final ValueChanged<bool> onAgreeTermsChanged;
  final bool isLoading;
  final bool canSubmit;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthCheckbox(
          value: agreeTerms,
          onChanged: onAgreeTermsChanged,
          labelText: AppCopy.text('ui49614039'),
        ),
        const SizedBox(height: AppTokens.space20),
        AuthButton(
          label: AppCopy.text('ui50dc6622'),
          isLoading: isLoading,
          onTap: canSubmit ? onSubmit : null,
        ),
      ],
    );
  }
}
