import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/features/auth/utils/password_strength.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_checkbox.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
import 'package:zap/features/auth/widgets/handle_availability_field.dart';
import 'package:zap/features/auth/widgets/password_strength_meter.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/shared/services/system/cloud_functions/zap_callable_exception.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key, this.handleService});

  final AccountHandleOperations? handleService;

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _handleController = TextEditingController();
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
  bool _handleAvailable = false;
  bool _handleSearchEnabled = true;
  bool _accountCreated = false;
  late final AccountHandleOperations _handleService;

  @override
  void initState() {
    super.initState();
    _handleService = widget.handleService ?? AccountHandleService();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _nameController.dispose();
    _handleController.dispose();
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

  void _onHandleAvailabilityChanged(bool available) {
    if (mounted && _handleAvailable != available) {
      setState(() => _handleAvailable = available);
    }
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreeTerms) {
      AppToast.error('Terms required',
          detail: 'Please accept terms & conditions.');
      return;
    }
    setState(() => _isLoading = true);
    try {
      final auth = Zap.find<AuthService>();
      if (!_accountCreated) {
        await auth.createUserWithEmailAndPassword(
          _emailController.text.trim(),
          _passwordController.text.trim(),
        );
        _accountCreated = true;
      }
      TextInput.finishAutofillContext();
      await auth.updateDisplayName(_nameController.text.trim());
      await _handleService.claim(
        handle: _handleController.text.trim(),
        displayName: _nameController.text.trim(),
        handleSearchEnabled: _handleSearchEnabled,
      );
      try {
        await auth.sendEmailVerification();
        if (mounted) AppToast.success('Verification email sent. Check inbox.');
      } catch (_) {}
      await Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      if (mounted) {
        if (e is ZapCallableException &&
            (e.code == 'already-exists' || e.code == 'failed-precondition')) {
          AppToast.error(
            'Username no longer available',
            detail: 'Choose another username and try again.',
          );
          _onHandleAvailabilityChanged(false);
          return;
        }
        final f = authFeedbackMessage(e,
            fallbackTitle: 'Signup failed',
            fallbackDetail: 'Please try again.');
        AppToast.error(f.title, detail: f.detail);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = AppTokens.mutedTextFor(context);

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
                prefixIcon: Icon(LucideIcons.user, size: 18, color: iconColor),
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.name],
                onFieldSubmitted: (_) => _emailFocus.requestFocus(),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Please enter your name'
                    : null,
              ),
              const SizedBox(height: AppTokens.space16),
              HandleAvailabilityField(
                controller: _handleController,
                onAvailabilityChanged: _onHandleAvailabilityChanged,
                service: _handleService,
              ),
              const SizedBox(height: AppTokens.space8),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Let people find me by username',
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          'This is separate from email search. You can change it later.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch(
                    value: _handleSearchEnabled,
                    onChanged: (value) =>
                        setState(() => _handleSearchEnabled = value),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space16),
              AuthTextField(
                label: 'Email',
                isRequired: true,
                hint: 'email@example.com',
                controller: _emailController,
                focusNode: _emailFocus,
                prefixIcon: Icon(LucideIcons.mail, size: 18, color: iconColor),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [
                  AutofillHints.newUsername,
                  AutofillHints.email
                ],
                onFieldSubmitted: (_) => _passwordFocus.requestFocus(),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Please enter a valid email'
                    : null,
              ),
              const SizedBox(height: AppTokens.space16),
              AuthTextField(
                label: 'Password',
                isRequired: true,
                hint: '••••••••',
                controller: _passwordController,
                focusNode: _passwordFocus,
                prefixIcon: Icon(LucideIcons.lock, size: 18, color: iconColor),
                obscure: true,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _confirmFocus.requestFocus(),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be at least 6 characters'
                    : null,
              ),
              ValueListenableBuilder<double>(
                valueListenable: _strength,
                builder: (context, value, _) =>
                    PasswordStrengthMeter(strength: value),
              ),
              const SizedBox(height: AppTokens.space8),
              AuthTextField(
                label: 'Confirm password',
                isRequired: true,
                hint: '••••••••',
                controller: _confirmPasswordController,
                focusNode: _confirmFocus,
                fieldKey: _confirmKey,
                prefixIcon:
                    Icon(LucideIcons.shield_check, size: 18, color: iconColor),
                obscure: true,
                textInputAction: TextInputAction.done,
                autofillHints: const [AutofillHints.newPassword],
                onFieldSubmitted: (_) => _handleSignup(),
                validator: (v) => (v != _passwordController.text)
                    ? 'Passwords do not match'
                    : null,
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
                onTap: _handleAvailable ? _handleSignup : null,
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
