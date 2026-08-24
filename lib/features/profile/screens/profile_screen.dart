import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/app/theme/theme_settings_state.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/utils/support_actions.dart';
import 'package:zap/features/profile/widgets/user_profile_card.dart';
import 'package:zap/features/profile/widgets/profile_settings_group.dart';
import 'package:zap/features/profile/widgets/sheets/edit_profile_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/notification_settings_sheet.dart';
import 'package:zap/features/profile/widgets/sheets/privacy_discovery_sheet.dart';
import 'package:zap/features/profile/widgets/profile_settings_tile.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AppConfirmSheet.show<void>(
      context: context,
      title: 'Log out',
      body: 'Sign out of Zap on this device?',
      confirmLabel: 'Log out',
      destructive: true,
      onConfirm: () async {
        await Zap.find<AuthService>().signOut();
        Zap.offAllNamed(AppRoutes.root);
      },
    );
  }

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

  Future<void> _reportIssue(BuildContext context) async {
    final locale = Localizations.localeOf(context).toString();
    final body = [
      'App version: ${await _appVersion()}',
      'Platform: ${Platform.operatingSystem}',
      'Locale: $locale',
    ].join('\n');
    final uri = Uri.parse(
      'mailto:${SupportActions.supportEmail}'
      '?subject=${Uri.encodeComponent('Zap â Issue report')}'
      '&body=${Uri.encodeComponent(body)}',
    );
    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!launched) {
        throw StateError('No mail client handled the link.');
      }
    } catch (e) {
      Zap.log('ProfileScreen: failed to open mail client: $e');
      SupportActions.copySupportEmail();
    }
  }

  Future<String> _appVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return '${info.version}+${info.buildNumber}';
    } catch (e) {
      Zap.log('ProfileScreen: failed to load app version: $e');
      return 'unknown';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeCtrl = ref.watch(themeSettingsProvider);
    final isDark = themeCtrl.selection != AppThemeSelection.light;

    return AppScaffold(
      ambient: AmbientMode.breathe,
      ambientColor: AppTokens.signalPurple,
      padding: EdgeInsets.zero,
      appBar: const AppAppBar(
        titleText: 'Profile',
      ),
      body: AppSignalBuilder(() {
        final authService = Zap.find<AuthService>();
        final user = authService.user;

        final userName = user?.displayName?.trim().isNotEmpty == true
            ? user!.displayName!.trim()
            : 'Zap user';
        final userEmail = user?.email ?? 'user@example.com';
        final username =
            userEmail.contains('@') ? userEmail.split('@').first : userEmail;

        return ResponsiveContent(
          padding: EdgeInsets.zero,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.space16,
                  vertical: AppTokens.space16,
                ),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    // ââ Hero card ââââââââââââââââââââââââââââââââââââââ
                    UserProfileCard(
                      name: userName,
                      subtitle: '@$username',
                      imageUrl: user?.photoURL,
                      onTap: () => EditProfileSheet.show(
                          context, userName, user?.photoURL),
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // ââ Account ââââââââââââââââââââââââââââââââââââââââ
                    const AppSectionHeader(title: 'Account', dim: true),
                    const SizedBox(height: AppTokens.space8),
                    ProfileSettingsGroup(
                      children: [
                        ProfileSettingsTile(
                          icon: Icons.person_outline_rounded,
                          title: 'Profile details',
                          onTap: () => Zap.toNamed(AppRoutes.accountData),
                        ),
                        ProfileSettingsTile(
                          icon: Icons.shield_outlined,
                          title: 'Password',
                          onTap: () => _sendPasswordReset(context, userEmail),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // ââ Preferences ââââââââââââââââââââââââââââââââââââ
                    const AppSectionHeader(title: 'Preferences', dim: true),
                    const SizedBox(height: AppTokens.space8),
                    ProfileSettingsGroup(
                      children: [
                        ProfileSettingsTile(
                          icon: Icons.dark_mode_outlined,
                          title: 'Dark mode',
                          trailing: AppToggle(
                            value: isDark,
                            onChanged: (val) {
                              themeCtrl.setSelection(
                                val
                                    ? AppThemeSelection.dark
                                    : AppThemeSelection.light,
                              );
                            },
                          ),
                        ),
                        ProfileSettingsTile(
                          icon: Icons.notifications_none_rounded,
                          title: 'Notifications',
                          onTap: NotificationSettingsSheet.show,
                        ),
                        ProfileSettingsTile(
                          icon: Icons.lock_outline_rounded,
                          title: 'Privacy & Discovery',
                          onTap: PrivacyDiscoverySheet.show,
                        ),
                        ProfileSettingsTile(
                          icon: Icons.language_rounded,
                          title: 'Language',
                          onTap: () => LanguagePickerSheet.show(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // ââ Support ââââââââââââââââââââââââââââââââââââââââ
                    const AppSectionHeader(title: 'Support', dim: true),
                    const SizedBox(height: AppTokens.space8),
                    ProfileSettingsGroup(
                      children: [
                        ProfileSettingsTile(
                          icon: Icons.headset_mic_outlined,
                          title: 'Support',
                          onTap: SupportActions.copySupportEmail,
                        ),
                        ProfileSettingsTile(
                          icon: Icons.error_outline_rounded,
                          title: 'Report an issue',
                          onTap: () => _reportIssue(context),
                        ),
                        ProfileSettingsTile(
                          icon: Icons.help_outline_rounded,
                          title: 'About Zap',
                          onTap: () => showAboutDialog(
                            context: context,
                            applicationName: 'Zap',
                            applicationVersion: '2.0.0',
                            applicationIcon: const FlutterLogo(size: 40),
                            applicationLegalese: 'Â© 2026 Zap Authors',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // ââ Danger zone ââââââââââââââââââââââââââââââââââââ
                    ProfileSettingsGroup(
                      children: [
                        ProfileSettingsTile(
                          icon: Icons.delete_outline_rounded,
                          title: 'Delete account',
                          destructive: true,
                          onTap: () => Zap.toNamed(AppRoutes.accountData),
                        ),
                        ProfileSettingsTile(
                          icon: Icons.logout_rounded,
                          title: 'Log out',
                          destructive: true,
                          onTap: () => _logout(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space40),
                    Center(
                      child: Text(
                        'Zap v2.0.0',
                        style: AppTokens.label.copyWith(
                          color: AppTokens.tertiaryTextFor(context),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space24),
                  ]),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
