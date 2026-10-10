import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/account_handle_service.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/features/auth/widgets/signup_form.dart';
import 'package:zap/shared/state/zap.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key, this.handleService});

  final AccountHandleOperations? handleService;

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: AppCopy.text('ui50dc6622'),
      subtitle: AppCopy.text('ui54251ef9'),
      form: SignupForm(handleService: handleService),
      footer: AuthFooterLink(
        prompt: 'Already have an account? ',
        actionLabel: 'Sign in',
        onTap: () => Zap.offNamed(AppRoutes.login),
      ),
    );
  }
}
