import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/app_text_field.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_snackbar.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/password_strength_meter.dart';
import 'package:zap/core/theme/app_tokens.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  final _usernameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  final _formKey = GlobalKey<FormState>();
  final _confirmKey = GlobalKey<FormFieldState<String>>();

  /// Only the meter listens, so typing a password no longer rebuilds the form.
  final _strength = ValueNotifier<double>(0);
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _usernameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _strength.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    _strength.value = _passwordStrength();
    // Editing the password after confirming it used to leave a stale "matched"
    // state behind, because the confirm field only revalidates on its own edits.
    if (_confirmPasswordController.text.isNotEmpty) {
      _confirmKey.currentState?.validate();
    }
  }

  double _passwordStrength() {
    final p = _passwordController.text;
    if (p.isEmpty) return 0;
    int score = 0;
    if (p.length >= 6) score++;
    if (p.length >= 10) score++;
    if (p.contains(RegExp(r'[0-9]'))) score++;
    if (p.contains(RegExp(r'[A-Z]')) || p.contains(RegExp(r'[^A-Za-z0-9]'))) {
      score++;
    }
    return score / 4.0;
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      final auth = Zap.find<AuthService>();
      await auth.createUserWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      // The credentials are known good now, so let the platform offer to save
      // them before we leave the screen.
      TextInput.finishAutofillContext();
      await auth.updateDisplayName(_usernameController.text.trim());
      try {
        await auth.sendEmailVerification();
        if (mounted) {
          AppSnackbar.show(
            context,
            'We sent a verification email. Check your inbox to continue.',
            type: AppSnackbarType.success,
          );
        }
      } catch (e) {
        if (mounted) {
          final f = authFeedbackMessage(
            e,
            fallbackTitle: 'Verification email failed',
            fallbackDetail: 'You can resend it from the next screen.',
          );
          AppSnackbar.show(
            context,
            '${f.title}: ${f.detail}',
            type: AppSnackbarType.error,
          );
        }
      }
      await Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      if (mounted) {
        final f = authFeedbackMessage(
          e,
          fallbackTitle: 'Signup failed',
          fallbackDetail: 'Please try again.',
        );
        AppSnackbar.show(
          context,
          '${f.title}: ${f.detail}',
          type: AppSnackbarType.error,
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Create your account',
      subtitle: 'Start sharing files with friends in seconds.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Display name',
                hint: 'How friends will see you',
                controller: _usernameController,
                focusNode: _usernameFocus,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                validator: (v) =>
                    (v == null || v.trim().isEmpty) ? 'Please enter a name' : null,
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: 'Email address',
                hint: 'name@example.com',
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.newUsername,
                  AutofillHints.email,
                ],
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Please enter a valid email'
                    : null,
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: 'Password',
                hint: 'At least 6 characters',
                controller: _passwordController,
                focusNode: _passwordFocus,
                obscure: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              ValueListenableBuilder<double>(
                valueListenable: _strength,
                builder: (context, value, _) =>
                    PasswordStrengthMeter(strength: value),
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: 'Confirm password',
                hint: 'Repeat your password',
                controller: _confirmPasswordController,
                focusNode: _confirmFocus,
                fieldKey: _confirmKey,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                autovalidateMode: AutovalidateMode.onUserInteraction,
                onFieldSubmitted: (_) => _handleSignup(),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Please confirm your password';
                  }
                  return v != _passwordController.text
                      ? 'Passwords do not match'
                      : null;
                },
              ),
              const SizedBox(height: AppTokens.space24),
              AppButton(
                label: 'Create account',
                variant: AppButtonVariant.primary,
                isLoading: _isLoading,
                onTap: _handleSignup,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
      footer: AuthFooterLink(
        prompt: 'Already have an account?',
        actionLabel: 'Sign in',
        // offNamed, not back(): signup is reachable from the auth wrapper with no
        // back stack behind it.
        onTap: () => Zap.offNamed(AppRoutes.login),
      ),
    );
  }
}
