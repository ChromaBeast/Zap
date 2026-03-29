import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/features/auth/utils/auth_feedback_messages.dart';
import 'package:unishare_app/shared/widgets/feedback/app_toast.dart';
import 'package:unishare_app/shared/widgets/forms/custom_button.dart';
import 'package:unishare_app/features/auth/widgets/auth_shell.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  final AuthService _authService = Get.find<AuthService>();
  bool _isResending = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    unawaited(_checkVerification(showSuccessToast: false));
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_checkVerification(showSuccessToast: false));
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _resendVerificationEmail() async {
    if (_isResending) return;
    setState(() => _isResending = true);
    try {
      await _authService.sendEmailVerification();
      final email = _authService.currentUser?.email;
      AppToast.success(
        'Verification email sent',
        detail: email == null
            ? 'Check your inbox and spam folder.'
            : 'We sent a new link to $email.',
      );
    } catch (error) {
      final feedback = authFeedbackMessage(
        error,
        fallbackTitle: 'Could not resend email',
        fallbackDetail: 'Try again in a moment.',
      );
      AppToast.error(feedback.title, detail: feedback.detail);
    } finally {
      if (mounted) {
        setState(() => _isResending = false);
      }
    }
  }

  Future<void> _checkVerification({required bool showSuccessToast}) async {
    if (_isChecking) return;
    setState(() => _isChecking = true);
    try {
      final user = await _authService.refreshCurrentUser();
      if (!mounted) return;
      if (user?.emailVerified == true) {
        if (showSuccessToast) {
          AppToast.success(
            'Email verified',
            detail: 'Opening UniShare...',
          );
        }
        await Get.offAllNamed(AppRoutes.root);
        return;
      }

      if (showSuccessToast) {
        AppToast.info(
          'Still waiting for verification',
          detail: 'Open the link in your email, then tap check again.',
        );
      }
    } catch (error) {
      final feedback = authFeedbackMessage(
        error,
        fallbackTitle: 'Could not refresh status',
        fallbackDetail: 'Try again in a moment.',
      );
      if (showSuccessToast && mounted) {
        AppToast.error(feedback.title, detail: feedback.detail);
      }
    } finally {
      if (mounted) {
        setState(() => _isChecking = false);
      }
    }
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (!mounted) return;
    Get.offAllNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    final email = _authService.currentUser?.email ?? 'your email inbox';

    return AuthShell(
      title: 'Verify your email',
      subtitle:
          'We sent a link to $email. Verify it to finish setting up UniShare.',
      showLegalFooter: false,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: Theme.of(context).dividerColor.withValues(alpha: 0.6),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        Icons.mark_email_read_outlined,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        'Check inbox and spam. Verification is required before you can use sharing.',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              height: 1.45,
                            ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'If you do not see the email, resend it or refresh after opening the link.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.68),
                        height: 1.45,
                      ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          CustomButton(
            text: _isChecking ? 'Checking...' : 'Check Again',
            isLoading: _isChecking,
            onPressed: () => _checkVerification(showSuccessToast: true),
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: _isResending ? 'Resending...' : 'Resend Verification Email',
            isLoading: _isResending,
            type: ButtonType.outline,
            onPressed: _resendVerificationEmail,
          ),
        ],
      ),
      footer: TextButton(
        onPressed: _signOut,
        child: const Text('Sign Out and Return to Login'),
      ),
    );
  }
}
