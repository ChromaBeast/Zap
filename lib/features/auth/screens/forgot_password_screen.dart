import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_back_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/auth_text_field.dart';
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
        fallbackTitle: AppCopy.text('ui93a27e55'),
        fallbackDetail: AppCopy.text('ui743c7de0'),
      );
      AppToast.error(feedback.title, detail: feedback.detail);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _backToLogin() => Zap.offNamed(AppRoutes.login);

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      transitionKey: _sentSuccess,
      title: _sentSuccess
          ? AppCopy.text('ui5213420e')
          : AppCopy.text('ui679a51e9'),
      subtitle: _sentSuccess
          ? AppCopy.text(
              'uidcd01328', [(_emailController.text.trim()).toString()])
          : AppCopy.text('ui1742ce50'),
      showLegalFooter: false,
      leading: AuthBackLink(
        label: AppCopy.text('ui5b7ba2af'),
        onTap: _backToLogin,
      ),
      heroIcon: _sentSuccess ? LucideIcons.mail_check : LucideIcons.lock,
      heroTone: _sentSuccess ? AppTokens.successFor(context) : null,
      form: _sentSuccess ? _sentBody() : _formBody(),
    );
  }

  Widget _sentBody() {
    return AuthButton(
      label: AppCopy.text('ui5b7ba2af'),
      onTap: _backToLogin,
    );
  }

  Widget _formBody() {
    final iconColor = AppTokens.mutedTextFor(context);

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AuthTextField(
              label: AppCopy.text('ui43352167'),
              isRequired: true,
              hint: AppCopy.text('ui94e61966'),
              controller: _emailController,
              focusNode: _emailFocus,
              prefixIcon: Icon(LucideIcons.mail, size: 20, color: iconColor),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              autofillHints: const [
                AutofillHints.username,
                AutofillHints.email
              ],
              onFieldSubmitted: (_) => _handleReset(),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return AppCopy.text('uid36dc6d0');
                }
                if (!value.contains('@')) return AppCopy.text('uib3bf70c');
                return null;
              },
            ),
            const SizedBox(height: AppTokens.space32),
            AuthButton(
              icon: const Icon(LucideIcons.send, size: 20, color: Colors.white),
              label: AppCopy.text('uie10f2988'),
              isLoading: _isLoading,
              onTap: _handleReset,
            ),
          ],
        ),
      ),
    );
  }
}
