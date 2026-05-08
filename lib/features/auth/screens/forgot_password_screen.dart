import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';

import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/shared/widgets/feedback/app_toast.dart';
import 'package:zap/shared/widgets/forms/custom_button.dart';
import 'package:zap/shared/widgets/forms/custom_text_field.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleReset() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await AppResources.find<AuthService>()
          .sendPasswordResetEmail(_emailController.text.trim());
      AppToast.success('Reset link sent',
          detail: 'If that email is registered, check your inbox.');
      AppResources.offAllNamed(AppRoutes.login);
    } catch (error) {
      final feedback = authFeedbackMessage(
        error,
        fallbackTitle: 'Reset failed',
        fallbackDetail: 'Please try again.',
      );
      AppToast.error(feedback.title, detail: feedback.detail);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Reset your password',
      subtitle: 'We will email you a secure reset link.',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomTextField(
                label: 'Email Address',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                prefixIcon: Icons.email_outlined,
                autofillHints: const [AutofillHints.email],
                textInputAction: TextInputAction.done,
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
              const SizedBox(height: 20),
              CustomButton(
                text: 'Send Reset Link',
                isLoading: _isLoading,
                onPressed: _handleReset,
              ),
            ],
          ),
        ),
      ),
      footer: Center(
        child: TextButton(
          onPressed: () => AppResources.offNamed(AppRoutes.login),
          child: const Text('Back to Login'),
        ),
      ),
    );
  }
}
