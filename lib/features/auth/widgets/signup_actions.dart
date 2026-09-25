import 'package:flutter/material.dart';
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
          labelText: 'I agree with the terms and conditions',
        ),
        const SizedBox(height: AppTokens.space24),
        AuthButton(
          label: 'Create account',
          isLoading: isLoading,
          onTap: canSubmit ? onSubmit : null,
        ),
      ],
    );
  }
}
