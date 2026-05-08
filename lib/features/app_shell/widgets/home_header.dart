import 'package:flutter/material.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/utils/asset_directory.dart';
import 'package:zap/shared/widgets/identity/deterministic_avatar.dart';
import 'package:zap/shared/widgets/surfaces/custom_app_bar.dart';

class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key});

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppSignalBuilder(() {
      final authService = AppResources.find<AuthService>();
      authService.user; // reactive read
      final user = authService.currentUser;
      final name = user?.displayName?.split(' ').first ??
          user?.email?.split('@').first ??
          'there';

      return CustomAppBar(
        title: '${_greeting()}, $name',
        subtitle: 'Zap',
        leading: const _AppLogo(),
        subtitleStyle: theme.textTheme.bodySmall?.copyWith(
          color: AppTheme.primaryColor,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
        actions: [
          IconButton(
            tooltip: 'Search',
            onPressed: () => AppResources.toNamed(AppRoutes.globalSearch),
            icon: const Icon(Icons.search_rounded),
          ),
          _ProfileAvatar(
            uid: user?.uid,
            email: user?.email,
            displayName: user?.displayName,
          ),
        ],
      );
    });
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 32,
      height: 32,
      child: Image.asset(
        AssetDirectory.logo,
        fit: BoxFit.contain,
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String? uid;
  final String? email;
  final String? displayName;

  const _ProfileAvatar({
    required this.uid,
    required this.email,
    required this.displayName,
  });

  @override
  Widget build(BuildContext context) {
    return DeterministicAvatar(
      uid: uid,
      email: email,
      displayName: displayName,
      radius: 26,
      iconSize: 24,
      onTap: () => AppResources.toNamed(AppRoutes.profile),
    );
  }
}
