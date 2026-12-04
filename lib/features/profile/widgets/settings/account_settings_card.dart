import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/features/profile/widgets/settings/settings_hairline_divider.dart';
import 'package:zap/shared/services/system/error/error_feedback.dart';

class AccountSettingsCard extends StatelessWidget {
  const AccountSettingsCard({super.key});

  Future<void> _sendPasswordReset(BuildContext context, String email) async {
    await AppConfirmSheet.show<void>(
      context: context,
      title: AppCopy.text('ui679a51e9'),
      body: AppCopy.text('uid479447a', [(email).toString()]),
      confirmLabel: AppCopy.text('ui54c6f521'),
      onConfirm: () async {
        try {
          await Zap.find<AuthService>().sendPasswordResetEmail(email);
          AppToast.success(AppCopy.text('ui38e640cf'));
        } catch (e) {
          AppToast.error(AppCopy.text('ui336da2ba'),
              detail: ErrorFeedbackMapper.toastDetail(e));
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final user =
        Zap.isRegistered<AuthService>() ? Zap.find<AuthService>().user : null;
    final email = user?.email ?? '';

    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
      child: Column(
        children: [
          AppSettingsTile(
            icon: Icons.badge_outlined,
            title: AppCopy.text('ui54d2ca80'),
            subtitle: AppCopy.text('uia4b2c4d7'),
            trailing: const AppSettingsChevron(),
            onTap: () => Zap.toNamed(AppRoutes.accountData),
          ),
          if (email.isNotEmpty) ...[
            const SettingsHairlineDivider(),
            AppSettingsTile(
              icon: Icons.lock_reset_rounded,
              title: AppCopy.text('ui679a51e9'),
              subtitle: AppCopy.text('ui6d09e012', [(email).toString()]),
              onTap: () => _sendPasswordReset(context, email),
            ),
          ],
        ],
      ),
    );
  }
}
