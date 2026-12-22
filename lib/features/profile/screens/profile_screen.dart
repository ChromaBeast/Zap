import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/features/profile/controllers/profile_feature_state.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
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

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileCtrl = ref.watch(profileStateProvider);

    return AppScaffold(
      ambient: AmbientMode.none,
      ambientColor: AppTokens.signalBlue,
      padding: EdgeInsets.zero,
      body: _ProfileBody(
        profileCtrl: profileCtrl,
        authService: ref.watch(authServiceProvider),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  final bool fullWidth;
  final bool busy;

  const _LogoutButton({
    required this.onTap,
    this.fullWidth = false,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return AppButton(
      label: AppCopy.text('ui88c6d8b5'),
      icon: Icons.logout_rounded,
      variant: AppButtonVariant.ghost,
      size: fullWidth ? AppButtonSize.md : AppButtonSize.sm,
      fullWidth: fullWidth,
      loading: busy,
      onTap: busy ? null : onTap,
    );
  }
}

class _ProfileBody extends StatefulWidget {
  const _ProfileBody({required this.profileCtrl, required this.authService});

  final ProfileFeatureState profileCtrl;
  final AuthService authService;

  @override
  State<_ProfileBody> createState() => _ProfileBodyState();
}

class _ProfileBodyState extends State<_ProfileBody> {
  String? _handle;
  bool _loggingOut = false;

  ProfileFeatureState get profileCtrl => widget.profileCtrl;

  @override
  void initState() {
    super.initState();
    _loadHandle();
  }

  /// Cached so [build] stays synchronous; null hides the @handle entirely.
  Future<void> _loadHandle() async {
    try {
      final handle = await widget.authService.currentAccountHandle();
      if (!mounted || handle == _handle) return;
      setState(() => _handle = handle);
    } catch (_) {
      // Leave the handle hidden rather than showing a made-up one.
    }
  }

  Future<void> _logout(BuildContext context) async {
    if (_loggingOut) return;
    await Zap.dialog<void>(
      AppConfirmDialog(
        icon: LucideIcons.log_out,
        titleText: AppCopy.text('ui88c6d8b5'),
        contentText: AppCopy.text('ui114b5092'),
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () => Zap.back(),
        primaryLabel: AppCopy.text('ui88c6d8b5'),
        onPrimary: () {
          Zap.back();
          _performLogout();
        },
      ),
    );
  }

  Future<void> _performLogout() async {
    if (mounted) setState(() => _loggingOut = true);
    try {
      await widget.authService.signOut();
      Zap.offAllNamed(AppRoutes.root);
    } catch (e) {
      AppToast.error(AppCopy.text('uiCouldNotSignOut'));
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  List<Widget> _statsSection() => [
        ProfileStatsRow(
          filesShared: profileCtrl.totalFiles.value,
          friendCount: profileCtrl.friendCount,
          deviceCount: profileCtrl.deviceCount,
        ),
        const SizedBox(height: AppTokens.space16),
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
      ];

  @override
  Widget build(BuildContext context) {
    return AppSignalBuilder(() {
      final user = widget.authService.user;
      final savedName = _savedDisplayName(user?.displayName);
      final userEmail = user?.email ?? '';
      final handle = _handle;
      final details = [
        if (handle != null && handle.isNotEmpty) '@$handle',
        if (userEmail.isNotEmpty) userEmail,
      ];
      final logout = _logout;

      return ResponsiveContent(
        padding: EdgeInsets.zero,
        child: CustomScrollView(
          slivers: [
            // Same large header as History and Friends.
            SliverToBoxAdapter(
              child: AppPageHeader(
                title: AppCopy.text('uicd17328e'),
                actions: [
                  AppPageHeaderButton(
                    icon: Icons.settings_outlined,
                    tooltip: AppCopy.text('ui4b058728'),
                    onPressed: () => Zap.toNamed(AppRoutes.settings),
                  ),
                ],
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.space16,
                vertical: AppTokens.space8,
              ),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  // ── 1. Hero Card: Avatar & Handle ──────────────────
                  UserProfileCard(
                    name: savedName.isNotEmpty
                        ? savedName
                        : AppCopy.text('uiZapUser'),
                    details: details,
                    trailing: _LogoutButton(
                        onTap: () => logout(context), busy: _loggingOut),
                    imageUrl: user?.photoURL,
                    onTap: () => EditProfileSheet.show(
                      context,
                      savedName,
                      user?.photoURL,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space16),

                  ..._statsSection(),

                  // ── 4. Log out (in the hero on wide layouts) ─────
                  LayoutBuilder(
                    builder: (context, c) => c.maxWidth >= 610
                        ? const SizedBox.shrink()
                        : _LogoutButton(
                            onTap: () => logout(context),
                            busy: _loggingOut,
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

/// The stored name; "Zap user" is only shown, never saved back. Older builds
/// could save that placeholder itself, so it counts as no name.
String _savedDisplayName(String? raw) {
  final name = raw?.trim() ?? '';
  final isPlaceholder =
      name == 'Zap user' || name == AppCopy.text('uiZapUser');
  return isPlaceholder ? '' : name;
}
