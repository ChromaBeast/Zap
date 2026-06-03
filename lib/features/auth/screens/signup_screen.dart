import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/zap_text_field.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/core/theme/zap_tokens.dart';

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
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleSignup() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      try {
        final authService = Zap.find<AuthService>();
        await authService.createUserWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        await authService.updateDisplayName(_usernameController.text.trim());
        try {
          await authService.sendEmailVerification();
          if (mounted) {
            ZapSnackbar.show(
              context,
              'We sent a verification email. Check your inbox to continue.',
              type: ZapSnackbarType.success,
            );
          }
        } catch (error) {
          if (mounted) {
            final feedback = authFeedbackMessage(
              error,
              fallbackTitle: 'Verification email not sent',
              fallbackDetail: 'Open the verification screen and try again.',
            );
            ZapSnackbar.show(
              context,
              '${feedback.title}: ${feedback.detail}',
              type: ZapSnackbarType.error,
            );
          }
        }
        await Zap.offAllNamed(AppRoutes.root);
      } catch (error) {
        if (!mounted) return;
        final feedback = authFeedbackMessage(
          error,
          fallbackTitle: 'Signup failed',
          fallbackDetail: 'Please try again.',
        );
        ZapSnackbar.show(
          context,
          '${feedback.title}: ${feedback.detail}',
          type: ZapSnackbarType.error,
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
      title: 'Create your account',
      subtitle: 'Start sharing files with friends in seconds.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ZapTextField(
                label: 'Display Name',
                hint: 'John Doe',
                controller: _usernameController,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Email Address',
                hint: 'name@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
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
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Password',
                hint: 'Enter password',
                controller: _passwordController,
                obscure: true,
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
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Confirm Password',
                hint: 'Confirm password',
                controller: _confirmPasswordController,
                obscure: true,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please confirm your password';
                  }
                  if (value != _passwordController.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: ZapTokens.space24),
              ZapButton(
                label: 'Sign Up',
                variant: ZapButtonVariant.primary,
                isLoading: _isLoading,
                onTap: _handleSignup,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
      footer: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            "Already have an account? ",
            style: ZapTokens.bodyMd.copyWith(
              color: ZapTokens.mutedTextFor(context),
            ),
          ),
          TextButton(
            onPressed: () => Zap.back(),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Login',
              style: ZapTokens.label.copyWith(
                color: ZapTokens.signalBlue,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
