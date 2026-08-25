import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/features/auth/utils/password_strength.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_checkbox.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
import 'package:zap/features/auth/widgets/password_strength_meter.dart';
import 'package:zap/core/theme/app_tokens.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _nameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();
  final _formKey = GlobalKey<FormState>();
  final _confirmKey = GlobalKey<FormFieldState<String>>();
  final _strength = ValueNotifier<double>(0);
  bool _isLoading = false;
  bool _agreeTerms = true;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
    _strength.dispose();
    super.dispose();
  }

  void _onPasswordChanged() {
    _strength.value = calculatePasswordStrength(_passwordController.text);
    if (_confirmPasswordController.text.isNotEmpty) {
      _confirmKey.currentState?.validate();
    }
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreeTerms) {
      AppToast.error('Terms required', detail: 'Please accept terms & conditions.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final auth = Zap.find<AuthService>();
      await auth.createUserWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      TextInput.finishAutofillContext();
      await auth.updateDisplayName(_nameController.text.trim());
      try {
        await auth.sendEmailVerification();
        if (mounted) AppToast.success('Verification email sent. Check inbox.');
      } catch (_) {}
      await Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      if (mounted) {
        final f = authFeedbackMessage(e, fallbackTitle: 'Signup failed', fallbackDetail: 'Please try again.');
        AppToast.error(f.title, detail: f.detail);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const iconColor = Color(0xFF94A3B8);

    return AuthShell(
      title: 'Create account',
      subtitle: 'Create an account to continue',
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                label: 'Full name',
                isRequired: true,
                hint: 'John Doe',
                controller: _nameController,
                focusNode: _nameFocus,
                prefixIcon: const Icon(LucideIcons.user, size: 18, color: iconColor),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Please enter your name' : null,
              ),
              const SizedBox(height: AppTokens.space16),
              AuthTextField(
                label: 'Email',
                isRequired: true,
                hint: 'email@example.com',
                controller: _emailController,
                focusNode: _emailFocus,
                prefixIcon: const Icon(LucideIcons.mail, size: 18, color: iconColor),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newUsername, AutofillHints.email],
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (v) => (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,
              ),
              const SizedBox(height: AppTokens.space16),
              AuthTextField(
                label: 'Password',
                isRequired: true,
                hint: '••••••••',
                controller: _passwordController,
                focusNode: _passwordFocus,
                prefixIcon: const Icon(LucideIcons.lock, size: 18, color: iconColor),
                obscure: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                validator: (v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null,
              ),
              ValueListenableBuilder<double>(
                valueListenable: _strength,
                builder: (context, value, _) => PasswordStrengthMeter(strength: value),
              ),
              const SizedBox(height: AppTokens.space16),
              AuthTextField(
                label: 'Confirm password',
                isRequired: true,
                hint: '••••••••',
                controller: _confirmPasswordController,
                focusNode: _confirmFocus,
                fieldKey: _confirmKey,
                prefixIcon: const Icon(LucideIcons.shield_check, size: 18, color: iconColor),
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _handleSignup(),
                validator: (v) => (v != _passwordController.text) ? 'Passwords do not match' : null,
              ),
              const SizedBox(height: AppTokens.space16),
              AuthCheckbox(
                value: _agreeTerms,
                onChanged: (v) => setState(() => _agreeTerms = v),
                labelText: 'I agree with the terms and conditions',
              ),
              const SizedBox(height: AppTokens.space24),
              AuthButton(
                label: 'Create account',
                isLoading: _isLoading,
                onTap: _handleSignup,
              ),
            ],
          ),
        ),
      ),
      footer: AuthFooterLink(
        prompt: 'Already have an account? ',
        actionLabel: 'Sign in',
        onTap: () => Zap.offNamed(AppRoutes.login),
      ),
    );
  }
}
