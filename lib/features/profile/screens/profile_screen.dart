import 'package:zap/l10n/app_copy.dart';
import 'package:flutter/material.dart';
import 'package:zap/features/profile/widgets/settings/settings_section_label.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/widgets/display/profile_stats_row.dart';
import 'package:zap/features/profile/widgets/display/storage_card.dart';
import 'package:zap/features/profile/widgets/profile_settings_group.dart';
import 'package:zap/features/profile/widgets/profile_settings_tile.dart';
import 'package:zap/features/profile/widgets/sheets/edit_profile_sheet.dart';
import 'package:zap/features/profile/widgets/user_profile_card.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AppConfirmSheet.show<void>(
      context: context,
      title: AppCopy.text('ui88c6d8b5'),
      body: AppCopy.text('ui114b5092'),
      confirmLabel: AppCopy.text('ui88c6d8b5'),
      destructive: true,
      onConfirm: () async {
        await Zap.find<AuthService>().signOut();
        Zap.offAllNamed(AppRoutes.root);
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileCtrl = ref.watch(profileStateProvider);

    return AppScaffold(
      ambient: AmbientMode.none,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      appBar: AppAppBar(
        titleText: AppCopy.text('uicd17328e'),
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
                    // ── 1. Hero Card: Avatar & Handle ──────────────────
                    UserProfileCard(
                      name: userName,
                      subtitle: '@$username',
                      imageUrl: user?.photoURL,
                      onTap: () => EditProfileSheet.show(
                        context,
                        userName,
                        user?.photoURL,
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),

                    // ── 2. Stats Row ───────────────────────────────────
                    ProfileStatsRow(
                      filesShared: profileCtrl.totalFiles.value,
                      friendCount: profileCtrl.friendCount,
                      deviceCount: profileCtrl.deviceCount,
                    ),
                    const SizedBox(height: AppTokens.space16),

                    // ── 3. Storage & Activity Card ─────────────────────
                    StorageCard(
                      totalBytes: profileCtrl.totalBytes,
                      totalFiles: profileCtrl.totalFiles.value,
                      friendCount: profileCtrl.friendCount,
                      deviceCount: profileCtrl.deviceCount,
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // ── 4. Consolidated Settings Entry ─────────────────
                    SettingsSectionLabel(AppCopy.text('ui81f51acc')),
                    const SizedBox(height: AppTokens.space8),
                    ProfileSettingsGroup(
                      children: [
                        ProfileSettingsTile(
                          icon: Icons.settings_rounded,
                          title: AppCopy.text('ui4b058728'),
                          onTap: () => Zap.toNamed(AppRoutes.settings),
                        ),
                        ProfileSettingsTile(
                          icon: Icons.logout_rounded,
                          title: AppCopy.text('ui88c6d8b5'),
                          destructive: true,
                          onTap: () => _logout(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space32),
                    const Center(
                      child: AppVersionLabel(),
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
