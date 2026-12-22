import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/services/auth/auth_session_persistence.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_checkbox.dart';
import 'package:zap/features/auth/widgets/auth_error_banner.dart';
import 'package:zap/features/auth/widgets/auth_inline_link.dart';
import 'package:zap/features/auth/widgets/auth_or_divider.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/keyboard_safe_target.dart';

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
  AuthFeedbackMessage? _error;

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
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      await applyStaySignedIn(_rememberMe);
      await Zap.find<AuthService>().signInWithEmailAndPassword(
        _emailController.text.trim(),
        _passwordController.text,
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
      setState(() => _error = feedback);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final iconColor = AppTokens.mutedTextFor(context);

    return AuthShell(
      title: AppCopy.text('ui744be623'),
      subtitle: AppCopy.text('ui377594b4'),
      form: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null) ...[
                AuthErrorBanner(
                  feedback: _error!,
                  onDismiss: () => setState(() => _error = null),
                ),
                const SizedBox(height: AppTokens.space16),
              ],
              _EmailField(
                iconColor: iconColor,
                emailController: _emailController,
                emailFocus: _emailFocus,
                passwordFocus: _passwordFocus,
              ),
              const SizedBox(height: AppTokens.space16),
              _PasswordField(
                iconColor: iconColor,
                passwordController: _passwordController,
                passwordFocus: _passwordFocus,
                handleLogin: _handleLogin,
              ),
              const SizedBox(height: AppTokens.space12),
              // Wrap so large text moves "Forgot password?" onto its own line
              // instead of squeezing "Remember me" a few letters per line.
              _LoginOptionsRow(
                rememberMe: _rememberMe,
                onRememberMeChanged: (v) => setState(() => _rememberMe = v),
              ),
              // The Remember me row is a 48dp target, so less gap is needed.
              const SizedBox(height: AppTokens.space16),
              KeyboardSafeTarget(
                focusNode: _passwordFocus,
                child: AuthButton(
                  label: AppCopy.text('ui744be623'),
                  isLoading: _isLoading,
                  onTap: _handleLogin,
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              const AuthOrDivider(),
              const SizedBox(height: AppTokens.space16),
              AuthButton(
                label: AppCopy.text('ui50dc6622'),
                isOutlined: true,
                onTap: () => Zap.toNamed(AppRoutes.signup),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmailField extends StatelessWidget {
  const _EmailField({
    required this.iconColor,
    required this.emailController,
    required this.emailFocus,
    required this.passwordFocus,
  });

  final Color iconColor;
  final TextEditingController emailController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: AppCopy.text('ui43352167'),
      hint: AppCopy.text('ui94e61966'),
      controller: emailController,
      focusNode: emailFocus,
      prefixIcon: Icon(LucideIcons.mail, size: 20, color: iconColor),
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autofillHints: const [
        AutofillHints.username,
        AutofillHints.email,
      ],
      onFieldSubmitted: (_) => passwordFocus.requestFocus(),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppCopy.text('uid36dc6d0');
        }
        if (!value.contains('@')) return AppCopy.text('uib3bf70c');
        return null;
      },
    );
  }
}

class _PasswordField extends StatelessWidget {
  const _PasswordField({
    required this.iconColor,
    required this.passwordController,
    required this.passwordFocus,
    required this.handleLogin,
  });

  final Color iconColor;
  final TextEditingController passwordController;
  final FocusNode passwordFocus;
  final Future<void> Function() handleLogin;

  @override
  Widget build(BuildContext context) {
    return AuthTextField(
      label: AppCopy.text('ui2cc30838'),
      hint: '••••••••',
      controller: passwordController,
      focusNode: passwordFocus,
      prefixIcon: Icon(LucideIcons.lock, size: 20, color: iconColor),
      obscure: true,
      textInputAction: TextInputAction.done,
      autofillHints: const [AutofillHints.password],
      onFieldSubmitted: (_) => handleLogin(),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return AppCopy.text('uif8b9b41');
        }
        if (value.length < 6) return AppCopy.text('uic936ae54');
        return null;
      },
    );
  }
}

class _LoginOptionsRow extends StatelessWidget {
  const _LoginOptionsRow({
    required this.rememberMe,
    required this.onRememberMeChanged,
  });

  final bool rememberMe;
  final ValueChanged<bool> onRememberMeChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        // The apps always stay signed in, so only the web asks.
        if (canChooseToStaySignedIn)
          AuthCheckbox(
            value: rememberMe,
            onChanged: onRememberMeChanged,
            labelText: AppCopy.text('ui844e6efc'),
          ),
        AuthInlineLink(
          label: AppCopy.text('uie2619568'),
          onTap: () => Zap.toNamed(AppRoutes.forgotPassword),
        ),
      ],
    );
  }
}
