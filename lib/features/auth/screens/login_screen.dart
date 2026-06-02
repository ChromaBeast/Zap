import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/zap_text_field.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/core/theme/app_colors.dart';
import 'package:zap/core/theme/app_spacing.dart';
import 'package:zap/core/theme/app_text_styles.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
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
        await Zap.offAllNamed(AppRoutes.root);
      } catch (error) {
        if (!mounted) return;
        final feedback = authFeedbackMessage(
          error,
          fallbackTitle: 'Login failed',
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
      title: 'Welcome back',
      subtitle: 'Sign in to continue sharing files instantly.',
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
              const SizedBox(height: AppSpacing.md),
              ZapTextField(
                label: 'Password',
                hint: '••••••••',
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
              const SizedBox(height: AppSpacing.sm),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Zap.toNamed(AppRoutes.forgotPassword),
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    'Forgot Password?',
                    style: AppTextStyles.labelSmall.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              ZapButton(
                label: 'Sign In',
                variant: ZapButtonVariant.primary,
                isLoading: _isLoading,
                onTap: _handleLogin,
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
            "Don't have an account? ",
            style: AppTextStyles.bodyMedium.copyWith(
              color: AppColors.getTextSecondary(context),
            ),
          ),
          TextButton(
            onPressed: () => Zap.toNamed(AppRoutes.signup),
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'Create Account',
              style: AppTextStyles.labelLarge.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
