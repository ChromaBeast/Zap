import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/auth/utils/auth_feedback_messages.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/features/auth/widgets/auth_button.dart';
import 'package:zap/features/auth/widgets/auth_footer_link.dart';
import 'package:zap/features/auth/widgets/auth_shell.dart';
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
      AppToast.success(AppCopy.text('ui3ec793ba'));
    } catch (error) {
      if (!mounted) return;
      final f = authFeedbackMessage(error,
          fallbackTitle: AppCopy.text('uibb5088ab'),
          fallbackDetail: AppCopy.text('ui5a5fd5d'));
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
          AppToast.success(AppCopy.text('uid92a8284'));
        }
        await Zap.offAllNamed(AppRoutes.root);
        return;
      }
      if (showSuccessToast) {
        AppToast.info(AppCopy.text('ui39cc21f6'));
      }
    } catch (error) {
      final f = authFeedbackMessage(error,
          fallbackTitle: AppCopy.text('ui6dc44571'),
          fallbackDetail: AppCopy.text('ui5a5fd5d'));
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
    final brandBlue = AppTokens.signalBlue;

    return AuthShell(
      title: AppCopy.text('ui50ec3767'),
      subtitle: AppCopy.text('ui8904008f'),
      showLegalFooter: false,
      form: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: brandBlue.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(
                LucideIcons.mail_open,
                size: 38,
                color: brandBlue,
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
              color: brandBlue.withValues(alpha: 0.08),
              border: Border.all(
                color: brandBlue.withValues(alpha: 0.22),
                width: 1,
              ),
              borderRadius: BorderRadius.circular(AppTokens.radiusFull),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  LucideIcons.mail,
                  size: 16,
                  color: brandBlue,
                ),
                const SizedBox(width: AppTokens.space8),
                Flexible(
                  child: Text(
                    email,
                    style: AppTokens.titleMd.copyWith(
                      color: brandBlue,
                      fontSize: 14,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space24),
          AuthButton(
            label: AppCopy.text('uifdf49204'),
            isLoading: _isChecking,
            onTap: () => _checkVerification(showSuccessToast: true),
          ),
          const SizedBox(height: AppTokens.space12),
          AuthButton(
            label: _cooldownSeconds > 0
                ? AppCopy.text('ui45102e8a', [(_cooldownSeconds).toString()])
                : AppCopy.text('ui329d64e6'),
            isOutlined: true,
            onTap: _cooldownSeconds > 0 ? null : _resendVerificationEmail,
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
