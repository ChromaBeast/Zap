import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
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

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _emailFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  bool _sentSuccess = false;

  @override
  void dispose() {
    _emailController.dispose();
    _emailFocus.dispose();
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

  void _backToLogin() => Zap.offNamed(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    // One shell across both states, keyed on which one is showing, so the card
    // cross-fades its heading and body together instead of hard-cutting.
    return AuthShell(
      transitionKey: _sentSuccess,
      title: _sentSuccess ? 'Check your inbox' : 'Reset your password',
      subtitle: _sentSuccess
          ? 'We sent a reset link to ${_emailController.text.trim()}'
          : "Enter your email and we'll send a reset link.",
      form: _sentSuccess ? _sentBody() : _formBody(),
      // No footer in the success state: the primary button below already carries
      // this exact action, and the old version showed both.
      footer: _sentSuccess
          ? null
          : AuthFooterLink(
              actionLabel: 'Back to sign in',
              onTap: _backToLogin,
            ),
    );
  }

  Widget _sentBody() {
    return Column(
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
              LucideIcons.mail_check,
              size: 40,
              color: AppTokens.signalGreen,
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space32),
        AppButton(
          label: 'Back to sign in',
          variant: AppButtonVariant.primary,
          onTap: _backToLogin,
          fullWidth: true,
        ),
      ],
    );
  }

  Widget _formBody() {
    return AutofillGroup(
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
              textInputAction: TextInputAction.done,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email,
              ],
              onFieldSubmitted: (_) => _handleReset(),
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
              label: 'Send reset link',
              variant: AppButtonVariant.primary,
              isLoading: _isLoading,
              onTap: _handleReset,
              fullWidth: true,
            ),
          ],
        ),
      ),
    );
  }
}
