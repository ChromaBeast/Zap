import 'package:flutter/material.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/zap.dart';

class AccountSettingsCard extends StatelessWidget {
  const AccountSettingsCard({super.key});

  Future<void> _sendPasswordReset(BuildContext context, String email) async {
    await AppConfirmSheet.show<void>(
      context: context,
      title: 'Reset password',
      body: 'Send a password reset link to $email?',
      confirmLabel: 'Send link',
      onConfirm: () async {
        try {
          await Zap.find<AuthService>().sendPasswordResetEmail(email);
          AppToast.success('Password reset email sent');
        } catch (e) {
          AppToast.error('Failed to send reset email', detail: e.toString());
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = Zap.isRegistered<AuthService>()
        ? Zap.find<AuthService>().user
        : null;
    final email = user?.email ?? '';

    return AppCard(
      elevated: true,
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          AppSettingsTile(
            icon: Icons.badge_outlined,
            title: 'Account data & export',
            subtitle: 'Export transfer history or manage account data',
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => Zap.toNamed(AppRoutes.accountData),
          ),
          if (email.isNotEmpty) ...[
            const _HairlineDivider(),
            AppSettingsTile(
              icon: Icons.lock_reset_rounded,
              title: 'Reset password',
              subtitle: 'Send password reset link to $email',
              onTap: () => _sendPasswordReset(context, email),
            ),
          ],
        ],
      ),
    );
  }
}

class _HairlineDivider extends StatelessWidget {
  const _HairlineDivider();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 1,
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
      color: AppTokens.inkTertiary.withValues(alpha: 0.2),
    );
  }
}
