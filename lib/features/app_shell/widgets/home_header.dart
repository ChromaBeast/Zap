import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/shared/utils/asset_directory.dart';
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
    return Obx(() {
      final authService = Get.find<AuthService>();
      authService.user; // reactive read
      final user = authService.currentUser;
      final name = user?.displayName?.split(' ').first ??
          user?.email?.split('@').first ??
          'there';
      final initial = name.isNotEmpty ? name[0].toUpperCase() : 'U';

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
          _ProfileAvatar(initial: initial),
        ],
      );
    });
  }
}

class _AppLogo extends StatelessWidget {
  const _AppLogo();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: theme.cardColor.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.dividerColor.withValues(alpha: 0.86),
        ),
      ),
      alignment: Alignment.center,
      child: Image.asset(
        AssetDirectory.logoTransparent,
        width: 22,
        height: 22,
        color: AppTheme.primaryColor,
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String initial;
  const _ProfileAvatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkResponse(
      onTap: () => Get.toNamed(AppRoutes.profile),
      radius: 28,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          color: theme.cardColor.withValues(alpha: 0.96),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: theme.dividerColor.withValues(alpha: 0.82),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          initial,
          style: TextStyle(
            color: theme.colorScheme.onSurface,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}
