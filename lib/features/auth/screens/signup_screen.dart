import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/zap_text_field.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/core/widgets/zap_progress_bar.dart';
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
  void initState() {
    super.initState();
    _passwordController.addListener(_onPasswordChanged);
  }

  @override
  void dispose() {
    _passwordController.removeListener(_onPasswordChanged);
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _onPasswordChanged() => setState(() {});

  double _getPasswordStrength() {
    final p = _passwordController.text;
    if (p.isEmpty) return 0.0;
    int score = 0;
    if (p.length >= 6) score++;
    if (p.length >= 10) score++;
    if (p.contains(RegExp(r'[0-9]'))) score++;
    if (p.contains(RegExp(r'[A-Z]')) || p.contains(RegExp(r'[!@#\$&*~]'))) score++;
    return score / 4.0;
  }

  Future<void> _handleSignup() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _isLoading = true);
    try {
      final auth = Zap.find<AuthService>();
      await auth.createUserWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text.trim(),
      );
      await auth.updateDisplayName(_usernameController.text.trim());
      try {
        await auth.sendEmailVerification();
        if (mounted) {
          ZapSnackbar.show(
            context,
            'We sent a verification email. Check your inbox to continue.',
            type: ZapSnackbarType.success,
          );
        }
      } catch (e) {
        if (mounted) {
          final f = authFeedbackMessage(e, fallbackTitle: 'Verification fail', fallbackDetail: 'Please try again.');
          ZapSnackbar.show(context, '${f.title}: ${f.detail}', type: ZapSnackbarType.error);
        }
      }
      await Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      if (mounted) {
        final f = authFeedbackMessage(e, fallbackTitle: 'Signup failed', fallbackDetail: 'Please try again.');
        ZapSnackbar.show(context, '${f.title}: ${f.detail}', type: ZapSnackbarType.error);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strength = _getPasswordStrength();
    final barColor = strength <= 0.25
        ? ZapTokens.signalRose
        : strength <= 0.75
            ? ZapTokens.signalAmber
            : ZapTokens.signalGreen;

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
                validator: (v) => (v == null || v.isEmpty) ? 'Please enter a name' : null,
              ),
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Email Address',
                hint: 'name@example.com',
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? 'Please enter a valid email' : null,
              ),
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Password',
                hint: 'Enter password',
                controller: _passwordController,
                obscure: true,
                validator: (v) => (v == null || v.length < 6) ? 'Password must be at least 6 characters' : null,
              ),
              if (_passwordController.text.isNotEmpty) ...[
                const SizedBox(height: ZapTokens.space8),
                ZapProgressBar(value: strength, color: barColor),
              ],
              const SizedBox(height: ZapTokens.space16),
              ZapTextField(
                label: 'Confirm Password',
                hint: 'Confirm password',
                controller: _confirmPasswordController,
                obscure: true,
                validator: (v) => (v != _passwordController.text) ? 'Passwords do not match' : null,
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
          Text("Already have an account? ", style: ZapTokens.bodyMd.copyWith(color: ZapTokens.mutedTextFor(context))),
          TextButton(
            onPressed: () => Zap.back(),
            child: const Text('Login', style: TextStyle(fontWeight: FontWeight.bold, color: ZapTokens.signalBlue)),
          ),
        ],
      ),
    );
  }
}

