import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/zap_text_field.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_empty_state.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/core/theme/zap_tokens.dart';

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
      ZapSnackbar.show(
        context,
        '${feedback.title}: ${feedback.detail}',
        type: ZapSnackbarType.error,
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
        subtitle: 'If that email is registered, you will receive a reset link.',
        showLegalFooter: false,
        form: ZapEmptyState(
          iconData: LucideIcons.mail,
          headline: 'Reset Link Sent',
          subtext: 'We sent instructions to ${_emailController.text.trim()}',
          actionLabel: 'Back to Login',
          onAction: () => Zap.offAllNamed(AppRoutes.login),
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
              const SizedBox(height: ZapTokens.space24),
              ZapButton(
                label: 'Send Reset Link',
                variant: ZapButtonVariant.primary,
                isLoading: _isLoading,
                onTap: _handleReset,
                fullWidth: true,
              ),
            ],
          ),
        ),
      ),
      footer: Center(
        child: ZapButton(
          label: 'Back to Login',
          variant: ZapButtonVariant.ghost,
          onTap: () => Zap.offNamed(AppRoutes.login),
        ),
      ),
    );
  }
}
