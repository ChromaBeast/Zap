import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
import 'package:zap/core/widgets/zap_button.dart';
import 'package:zap/core/widgets/zap_card.dart';
import 'package:zap/core/widgets/zap_snackbar.dart';
import 'package:zap/core/theme/zap_tokens.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> with WidgetsBindingObserver {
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
      ZapSnackbar.show(context, 'Verification email sent.', type: ZapSnackbarType.success);
    } catch (error) {
      if (!mounted) return;
      final f = authFeedbackMessage(error, fallbackTitle: 'Resend failed', fallbackDetail: 'Try again soon.');
      ZapSnackbar.show(context, '${f.title}: ${f.detail}', type: ZapSnackbarType.error);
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
          ZapSnackbar.show(context, 'Email verified. Opening Zap...', type: ZapSnackbarType.success);
        }
        await Zap.offAllNamed(AppRoutes.root);
        return;
      }
      if (showSuccessToast) {
        ZapSnackbar.show(context, 'Still waiting for verification.', type: ZapSnackbarType.info);
      }
    } catch (error) {
      final f = authFeedbackMessage(error, fallbackTitle: 'Refresh failed', fallbackDetail: 'Try again soon.');
      if (showSuccessToast && mounted) {
        ZapSnackbar.show(context, '${f.title}: ${f.detail}', type: ZapSnackbarType.error);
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
      subtitle: 'We sent a verification link to your email.',
      showLegalFooter: false,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              padding: const EdgeInsets.all(ZapTokens.space16),
              decoration: BoxDecoration(
                color: ZapTokens.signalBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
                boxShadow: ZapTokens.glow(ZapTokens.signalBlue, 28),
              ),
              child: const Icon(LucideIcons.mail_open, size: 48, color: ZapTokens.signalBlue),
            ),
          ),
          const SizedBox(height: ZapTokens.space24),
          ZapCard(
            padding: const EdgeInsets.symmetric(horizontal: ZapTokens.space16, vertical: ZapTokens.space8),
            color: ZapTokens.signalPurple.withValues(alpha: 0.10),
            borderColor: ZapTokens.signalPurple.withValues(alpha: 0.18),
            borderRadius: ZapTokens.radiusFull,
            child: Center(
              child: Text(email, style: ZapTokens.titleMd.copyWith(color: ZapTokens.signalPurple)),
            ),
          ),
          const SizedBox(height: ZapTokens.space24),
          ZapButton(
            label: 'Check Verification Status',
            variant: ZapButtonVariant.primary,
            isLoading: _isChecking,
            onTap: () => _checkVerification(showSuccessToast: true),
          ),
          const SizedBox(height: ZapTokens.space16),
          ZapButton(
            label: _cooldownSeconds > 0 ? 'Resend Email (${_cooldownSeconds}s)' : 'Resend Email',
            variant: ZapButtonVariant.ghost,
            onTap: _cooldownSeconds > 0 ? null : _resendVerificationEmail,
          ),
        ],
      ),
      footer: Center(
        child: TextButton(
          onPressed: () async {
            await _authService.signOut();
            Zap.offAllNamed(AppRoutes.login);
          },
          child: const Text('Sign Out', style: TextStyle(fontWeight: FontWeight.bold, color: ZapTokens.signalRose)),
        ),
      ),
    );
  }
}

