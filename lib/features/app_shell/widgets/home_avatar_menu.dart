import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/widgets/home_header_visibility.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

/// Home app bar avatar. Its dot shows online visibility; tapping it opens a
/// menu with profile, the visibility toggle and settings.
class HomeAvatarMenu extends StatelessWidget {
  const HomeAvatarMenu({super.key, required this.auth, this.device});

  final AuthService auth;

  /// Null before the device session is up; the visibility item is hidden.
  final DeviceService? device;

  @override
  Widget build(BuildContext context) {
    final device = this.device;
    return AppSignalBuilder(() {
      final user = auth.user;
      final name = user?.displayName?.split(' ').first ??
          user?.email?.split('@').first ??
          '';
      final isVisible = device?.shareOnlineStatus.value ?? true;
      final success = AppTokens.successFor(context);
      final muted = AppTokens.mutedTextFor(context);

      return PopupMenuButton<VoidCallback>(
        tooltip: AppCopy.text('uicd17328e'),
        position: PopupMenuPosition.under,
        offset: const Offset(0, AppTokens.space8),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.r16),
        ),
        onSelected: (action) => action(),
        itemBuilder: (_) => [
          _item(
            context,
            icon: LucideIcons.user,
            label: AppCopy.text('uicd17328e'),
            onTap: () => Zap.toNamed(AppRoutes.profile),
          ),
          if (device != null)
            _item(
              context,
              icon: isVisible ? LucideIcons.eye : LucideIcons.eye_off,
              iconColor: isVisible ? success : muted,
              label: isVisible
                  ? AppCopy.text('uicb7a044f')
                  : AppCopy.text('uidbaec539'),
              onTap: () => HomeHeaderVisibility.toggle(context, isVisible),
            ),
          _item(
            context,
            icon: LucideIcons.settings,
            label: AppCopy.text('ui4b058728'),
            onTap: () => Zap.toNamed(AppRoutes.settings),
          ),
        ],
        // 48dp touch target around the 40dp avatar.
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: AppAvatar(
              size: 40,
              imageUrl: user?.photoURL,
              initials: name.isEmpty ? 'Z' : name.substring(0, 1),
              statusColor: isVisible ? success : muted,
            ),
          ),
        ),
      );
    });
  }

  PopupMenuItem<VoidCallback> _item(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return PopupMenuItem<VoidCallback>(
      value: onTap,
      child: Row(
        children: [
          Icon(icon, size: 18, color: iconColor ?? AppTokens.textFor(context)),
          const SizedBox(width: AppTokens.space12),
          Flexible(
            child: Text(
              label,
              style: AppTokens.bodyMd.copyWith(
                color: AppTokens.textFor(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
