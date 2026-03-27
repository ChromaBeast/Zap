import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/shared/widgets/forms/custom_button.dart';
import 'package:unishare_app/shared/widgets/forms/custom_text_field.dart';
import 'package:unishare_app/features/auth/widgets/auth_shell.dart';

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
      await Get.find<AuthService>()
          .sendPasswordResetEmail(_emailController.text.trim());
      AppToast.success('Reset link sent',
          detail: 'Check your email to reset your password.');
      Get.offNamed(AppRoutes.login);
    } catch (e) {
      AppToast.error('Reset failed', detail: e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Reset your password',
      subtitle: 'We will email you a secure reset link.',
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(
              label: 'Email Address',
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              prefixIcon: Icons.email_outlined,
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
      footer: Center(
        child: TextButton(
          onPressed: () => Get.offNamed(AppRoutes.login),
          child: const Text('Back to Login'),
        ),
      ),
    );
  }
}
