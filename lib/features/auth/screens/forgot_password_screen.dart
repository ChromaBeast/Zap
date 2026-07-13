import 'package:flutter/material.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/app_text_field.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_snackbar.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/core/theme/app_tokens.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _sentSuccess = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await Zap.find<AuthService>()
          .sendPasswordResetEmail(_emailController.text.trim());
      if (mounted) {
        setState(() => _sentSuccess = true);
      }
    } catch (error) {
      if (!mounted) return;
      final feedback = authFeedbackMessage(
        error,
        fallbackTitle: 'Reset failed',
        fallbackDetail: 'Please try again.',
      );
      AppSnackbar.show(
        context,
        '${feedback.title}: ${feedback.detail}',
        type: AppSnackbarType.error,
      );
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_sentSuccess) {
      return AuthShell(
        title: 'Check your inbox',
        subtitle: 'We sent a reset link to ${_emailController.text.trim()}',
        showLegalFooter: false,
        form: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                padding: const EdgeInsets.all(AppTokens.space20),
                decoration: BoxDecoration(
                  color: AppTokens.signalGreen.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                  boxShadow: AppTokens.glow(AppTokens.signalGreen, 28),
                ),
                child: const Icon(
                  Icons.mark_email_read_outlined,
                  size: 44,
                  color: AppTokens.signalGreen,
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space32),
            AppButton(
              label: 'Back to Login',
              variant: AppButtonVariant.primary,
              onTap: () => Zap.offAllNamed(AppRoutes.login),
              fullWidth: true,
            ),
          ],
        ),
      );
    }

    return AuthShell(
      title: 'Reset your password',
      subtitle: 'Enter your email and we\'ll send a reset link.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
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
              const SizedBox(height: AppTokens.space24),
              AppButton(
                label: 'Send Reset Link',
                variant: AppButtonVariant.primary,
                isLoading: _isLoading,
                onTap: _handleReset,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
      footer: Center(
        child: AppButton(
          label: 'Back to Login',
          variant: AppButtonVariant.ghost,
          onTap: () => Zap.offNamed(AppRoutes.login),
        ),
      ),
    );
  }
}
