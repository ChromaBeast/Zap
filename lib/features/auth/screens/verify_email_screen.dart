import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/core/widgets/app_button.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/core/theme/app_tokens.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen>
    with WidgetsBindingObserver {
  final AuthService _authService = Zap.find<AuthService>();
  bool _isChecking = false;
  int _cooldownSeconds = 0;
  Timer? _cooldownTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkVerification(showSuccessToast: false);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkVerification(showSuccessToast: false);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cooldownTimer?.cancel();
    super.dispose();
  }

  void _startCooldown() {
    setState(() => _cooldownSeconds = 30);
    _cooldownTimer?.cancel();
    _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_cooldownSeconds > 0) {
        setState(() => _cooldownSeconds--);
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendVerificationEmail() async {
    if (_cooldownSeconds > 0) return;
    try {
      await _authService.sendEmailVerification();
      if (!mounted) return;
      _startCooldown();
      AppToast.success('Verification email sent.');
    } catch (error) {
      if (!mounted) return;
      final f = authFeedbackMessage(error,
          fallbackTitle: 'Resend failed', fallbackDetail: 'Try again soon.');
      AppToast.error(f.title, detail: f.detail);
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
          AppToast.success('Email verified. Opening Zap.');
        }
        await Zap.offAllNamed(AppRoutes.root);
        return;
      }
      if (showSuccessToast) {
        AppToast.info('Still waiting for verification.');
      }
    } catch (error) {
      final f = authFeedbackMessage(error,
          fallbackTitle: 'Refresh failed', fallbackDetail: 'Try again soon.');
      if (showSuccessToast && mounted) {
        AppToast.error(f.title, detail: f.detail);
      }
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _authService.currentUser?.email ?? 'your email';

    return AuthShell(
      title: 'Verify your email',
      subtitle: 'Open the link we sent, then return here.',
      showLegalFooter: false,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(AppTokens.space20),
              decoration: BoxDecoration(
                color: AppTokens.signalBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                boxShadow: AppTokens.glow(AppTokens.signalBlue, 32),
              ),
              child: const Icon(
                LucideIcons.mail_open,
                size: 40,
                color: AppTokens.signalBlue,
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space20),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space12,
            ),
            decoration: BoxDecoration(
              color: AppTokens.signalBlue.withValues(alpha: 0.08),
              border: Border.all(
                color: AppTokens.signalBlue.withValues(alpha: 0.20),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  LucideIcons.mail,
                  size: 16,
                  color: AppTokens.signalBlue,
                ),
                const SizedBox(width: AppTokens.space8),
                Flexible(
                  child: Text(
                    email,
                    style: AppTokens.titleMd.copyWith(
                      color: AppTokens.signalBlue,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space24),
          AppButton(
            label: 'Check verification status',
            variant: AppButtonVariant.primary,
            isLoading: _isChecking,
            onTap: () => _checkVerification(showSuccessToast: true),
            fullWidth: true,
          ),
          const SizedBox(height: AppTokens.space12),
          AppButton(
            label: _cooldownSeconds > 0
                ? 'Resend email (${_cooldownSeconds}s)'
                : 'Resend email',
            variant: AppButtonVariant.ghost,
            onTap: _cooldownSeconds > 0 ? null : _resendVerificationEmail,
            fullWidth: true,
          ),
        ],
      ),
      footer: AuthFooterLink(
        actionLabel: 'Sign out',
        actionColor: AppTokens.signalRose,
        onTap: () async {
          await _authService.signOut();
          await Zap.offAllNamed(AppRoutes.login);
        },
      ),
    );
  }
}

