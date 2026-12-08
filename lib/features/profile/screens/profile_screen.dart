import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/features/profile/widgets/display/profile_stats_row.dart';
import 'package:zap/features/profile/widgets/display/storage_card.dart';
import 'package:zap/features/profile/widgets/sheets/edit_profile_sheet.dart';
import 'package:zap/features/profile/widgets/user_profile_card.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await Zap.dialog<void>(
      AppConfirmDialog(
        icon: LucideIcons.log_out,
        titleText: AppCopy.text('ui88c6d8b5'),
        contentText: AppCopy.text('ui114b5092'),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('ui88c6d8b5'),
        onPrimary: () async {
          Zap.back();
          await Zap.find<AuthService>().signOut();
          Zap.offAllNamed(AppRoutes.root);
        },
      ),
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
        actions: [
          AppIconButton(
            icon: Icons.settings_outlined,
            tooltip: AppCopy.text('ui4b058728'),
            onTap: () => Zap.toNamed(AppRoutes.settings),
          ),
          const SizedBox(width: AppTokens.space8),
        ],
      ),
      body: AppSignalBuilder(() => _ProfileBody(
            profileCtrl: profileCtrl,
            logout: _logout,
          )),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool fullWidth;

  const _LogoutButton({required this.onTap, this.fullWidth = false});

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppCopy.text('ui88c6d8b5'),
      icon: Icons.logout_rounded,
      variant: AppButtonVariant.ghost,
      size: fullWidth ? AppButtonSize.md : AppButtonSize.sm,
      fullWidth: fullWidth,
      onTap: onTap,
    );
  }
}

class _ProfileBody extends StatelessWidget {
  const _ProfileBody({
    required this.profileCtrl,
    required this.logout,
  });

  final ProfileFeatureState profileCtrl;
  final Future<void> Function(BuildContext) logout;

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final authService = Zap.find<AuthService>();
      final user = authService.user;

      final userName = user?.displayName?.trim().isNotEmpty == true
          ? user!.displayName!.trim()
          : AppCopy.text('uiZapUser');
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
                    subtitle: '@$username · $userEmail',
                    trailing: _LogoutButton(onTap: () => logout(context)),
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
                    videoBytes: profileCtrl.videoBytes.value,
                    imageBytes: profileCtrl.imageBytes.value,
                    documentBytes: profileCtrl.documentBytes.value,
                  ),
                  const SizedBox(height: AppTokens.space16),

                  // ── 4. Log out (in the hero on wide layouts) ─────
                  LayoutBuilder(
                    builder: (context, c) => c.maxWidth >= 610
                        ? const SizedBox.shrink()
                        : _LogoutButton(
                            onTap: () => logout(context),
                            fullWidth: true,
                          ),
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
    });
  }
}
