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
import 'package:zap/core/theme/app_tokens.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      try {
        await Zap.find<AuthService>().signInWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        // Closes the autofill scope so the platform offers to save the
        // credentials that just worked.
        TextInput.finishAutofillContext();
        await Zap.offAllNamed(AppRoutes.root);
      } catch (error) {
        if (!mounted) return;
        final feedback = authFeedbackMessage(
          error,
          fallbackTitle: 'Login failed',
          fallbackDetail: 'Please try again.',
        );
        AppSnackbar.show(
          context,
          '${feedback.title}: ${feedback.detail}',
          type: AppSnackbarType.error,
        );
      } finally {
        if (mounted) {
          setState(() => _isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Welcome back',
      subtitle: 'Sign in to continue sharing files instantly.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Email address',
                hint: 'name@example.com',
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email,
                ],
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  if (!value.contains('@')) {
                    return 'Please enter a valid email';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTokens.space16),
              AppTextField(
                label: 'Password',
                hint: 'Enter password',
                controller: _passwordController,
                focusNode: _passwordFocus,
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _handleLogin(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your password';
                  }
                  if (value.length < 6) {
                    return 'Password must be at least 6 characters';
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppTokens.space8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Zap.toNamed(AppRoutes.forgotPassword),
                  child: Text(
                    'Forgot password?',
                    style: AppTokens.bodyMd.copyWith(
                      color: AppTokens.signalBlue,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              AppButton(
                label: 'Sign in',
                variant: AppButtonVariant.primary,
                isLoading: _isLoading,
                onTap: _handleLogin,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
      footer: AuthFooterLink(
        prompt: "Don't have an account?",
        actionLabel: 'Create account',
        onTap: () => Zap.toNamed(AppRoutes.signup),
      ),
    );
  }
}
