import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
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
          label: AppCopy.text('ui2cc30838'),
          isRequired: true,
          hint: '••••••••',
          controller: passwordController,
          focusNode: passwordFocus,
          prefixIcon: Icon(LucideIcons.lock, size: 20, color: iconColor),
          obscure: true,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.newPassword],
          onFieldSubmitted: (_) => confirmFocus.requestFocus(),
          validator: (v) =>
              (v == null || v.length < 6) ? AppCopy.text('uic936ae54') : null,
        ),
        ValueListenableBuilder<double>(
          valueListenable: strength,
          builder: (context, value, _) =>
              PasswordStrengthMeter(strength: value),
        ),
        const SizedBox(height: AppTokens.space8),
        AuthTextField(
          label: AppCopy.text('ui5ad9dc20'),
          isRequired: true,
          hint: '••••••••',
          controller: confirmPasswordController,
          focusNode: confirmFocus,
          fieldKey: confirmKey,
          prefixIcon:
              Icon(LucideIcons.shield_check, size: 20, color: iconColor),
          obscure: true,
          textInputAction: TextInputAction.done,
          autofillHints: const [AutofillHints.newPassword],
          onFieldSubmitted: (_) => onSubmit(),
          validator: (v) => (v != passwordController.text)
              ? AppCopy.text('uia8bf4976')
              : null,
        ),
      ],
    );
  }
}
