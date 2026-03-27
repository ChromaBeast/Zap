import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/app_theme.dart';
import 'package:unishare_app/features/auth/services/auth/auth_service.dart';
import 'package:unishare_app/app/routes/app_routes.dart';
import 'package:unishare_app/shared/utils/asset_directory.dart';
import 'package:unishare_app/shared/widgets/surfaces/custom_app_bar.dart';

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
        subtitle: 'UniShare',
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
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppTheme.primaryColor,
            AppTheme.secondaryColor,
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppTheme.primaryColor.withValues(alpha: 0.24),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Image.asset(
        AssetDirectory.logoTransparent,
        width: 22,
        height: 22,
        color: Colors.white,
      ),
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  final String initial;
  const _ProfileAvatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    return InkResponse(
      onTap: () => Get.toNamed(AppRoutes.profile),
      radius: 28,
      child: Container(
        width: 52,
        height: 52,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppTheme.primaryColor.withValues(alpha: 0.16),
              AppTheme.accentTeal.withValues(alpha: 0.1),
            ],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: Theme.of(context).dividerColor.withValues(alpha: 0.82),
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          initial,
          style: const TextStyle(
            color: AppTheme.primaryColor,
            fontWeight: FontWeight.w800,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}
