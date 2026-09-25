import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
import 'package:zap/features/auth/widgets/password_strength_meter.dart';

class SignupPasswordFields extends StatelessWidget {
  const SignupPasswordFields({
    super.key,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.passwordFocus,
    required this.confirmFocus,
    required this.confirmKey,
    required this.strength,
    required this.onSubmit,
  });

  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final FocusNode passwordFocus;
  final FocusNode confirmFocus;
  final GlobalKey<FormFieldState<String>> confirmKey;
  final ValueNotifier<double> strength;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final iconColor = AppTokens.mutedTextFor(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuthTextField(
          label: 'Password',
          isRequired: true,
          hint: '••••••••',
          controller: passwordController,
          focusNode: passwordFocus,
          prefixIcon: Icon(LucideIcons.lock, size: 18, color: iconColor),
          obscure: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          onFieldSubmitted: (_) => confirmFocus.requestFocus(),
          validator: (v) => (v == null || v.length < 6)
              ? 'Password must be at least 6 characters'
              : null,
        ),
        ValueListenableBuilder<double>(
          valueListenable: strength,
          builder: (context, value, _) =>
              PasswordStrengthMeter(strength: value),
        ),
        const SizedBox(height: AppTokens.space8),
        AuthTextField(
          label: 'Confirm password',
          isRequired: true,
          hint: '••••••••',
          controller: confirmPasswordController,
          focusNode: confirmFocus,
          fieldKey: confirmKey,
          prefixIcon:
              Icon(LucideIcons.shield_check, size: 18, color: iconColor),
          obscure: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          onFieldSubmitted: (_) => onSubmit(),
          validator: (v) => (v != passwordController.text)
              ? 'Passwords do not match'
              : null,
        ),
      ],
    );
  }
}
