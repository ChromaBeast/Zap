import 'package:zap/l10n/app_copy.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/features/app_shell/widgets/home_header_button.dart';
import 'package:zap/features/app_shell/widgets/home_header_letter_reveal.dart';
import 'package:zap/features/app_shell/widgets/home_header_visibility.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCountAsync = ref.watch(unreadNotificationsCountProvider);
    final unreadCount = unreadCountAsync.value ?? 0;
    final mutedText = AppTokens.mutedTextFor(context);

    return AppSignalBuilder(() {
      final authService = Zap.find<AuthService>();
      final user = authService.user;
      final name = user?.displayName?.split(' ').first ??
          user?.email?.split('@').first ??
          'Friend';

      final device = Zap.maybeFind<DeviceService>(logOnFailure: false);
      final isVisible = device?.shareOnlineStatus.value ?? true;

      return Padding(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.space16,
          AppTokens.space8,
          AppTokens.space16,
          AppTokens.space12,
        ),
        child: Row(
          children: [
            Semantics(
              button: true,
              label: AppCopy.text('uicd17328e'),
              excludeSemantics: true,
              child: GestureDetector(
                onTap: () => Zap.toNamed(AppRoutes.profile),
                child: AppAvatar(
                  size: 56,
                  imageUrl: user?.photoURL,
                  initials: name.isEmpty ? 'Z' : name.substring(0, 1),
                  statusColor:
                      isVisible ? AppTokens.successFor(context) : mutedText,
                ),
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  LetterReveal(
                    text: 'Hey, $name',
                    style: AppTokens.displayMd.copyWith(
                      color: AppTokens.textFor(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  const HomeHeaderVisibility(),
                ],
              ),
            ),
            const SizedBox(width: AppTokens.space12),
            HomeHeaderButton(
              icon: LucideIcons.bell,
              tooltip: AppCopy.text('ui381d190f'),
              unreadCount: unreadCount,
              onTap: () => Zap.toNamed(AppRoutes.notifications),
            ),
            const SizedBox(width: AppTokens.space12),
            HomeHeaderButton(
              icon: LucideIcons.settings,
              tooltip: AppCopy.text('ui4b058728'),
              onTap: () => Zap.toNamed(AppRoutes.settings),
            ),
          ],
        ),
      );
    });
  }
}
