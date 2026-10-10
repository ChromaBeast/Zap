import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_checkbox.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_inline_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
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
  bool _rememberMe = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      await Zap.find<AuthService>().signInWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      TextInput.finishAutofillContext();
      await Zap.offAllNamed(AppRoutes.root);
    } catch (error) {
      if (!mounted) return;
      final feedback = authFeedbackMessage(
        error,
        fallbackTitle: AppCopy.text('uib62966b7'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
      AppToast.error(feedback.title, detail: feedback.detail);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = AppTokens.mutedTextFor(context);

    return AuthShell(
      title: AppCopy.text('ui1ed888f4'),
      subtitle: AppCopy.text('ui377594b4'),
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                label: AppCopy.text('ui43352167'),
                hint: AppCopy.text('ui94e61966'),
                controller: _emailController,
                focusNode: _emailFocus,
                prefixIcon: Icon(LucideIcons.mail, size: 18, color: iconColor),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.username,
                  AutofillHints.email
                ],
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppCopy.text('uid36dc6d0');
                  }
                  if (!value.contains('@')) return AppCopy.text('uib3bf70c');
                  return null;
                },
              ),
              const SizedBox(height: AppTokens.space16),
              AuthTextField(
                label: AppCopy.text('ui2cc30838'),
                hint: '••••••••',
                controller: _passwordController,
                focusNode: _passwordFocus,
                prefixIcon: Icon(LucideIcons.lock, size: 18, color: iconColor),
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.password],
                onFieldSubmitted: (_) => _handleLogin(),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return AppCopy.text('uif8b9b41');
                  }
                  if (value.length < 6) return AppCopy.text('uic936ae54');
                  return null;
                },
              ),
              const SizedBox(height: AppTokens.space12),
              Row(
                children: [
                  Expanded(
                    child: AuthCheckbox(
                      value: _rememberMe,
                      onChanged: (v) => setState(() => _rememberMe = v),
                      labelText: AppCopy.text('ui844e6efc'),
                    ),
                  ),
                  AuthInlineLink(
                    label: AppCopy.text('uie2619568'),
                    onTap: () => Zap.toNamed(AppRoutes.forgotPassword),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space24),
              AuthButton(
                label: AppCopy.text('ui744be623'),
                isLoading: _isLoading,
                onTap: _handleLogin,
              ),
            ],
          ),
        ),
      ),
      footer: AuthFooterLink(
        prompt: "Don't have an account? ",
        actionLabel: 'Create account',
        onTap: () => Zap.toNamed(AppRoutes.signup),
      ),
    );
  }
}
