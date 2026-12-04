import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/features/app_shell/widgets/home_avatar_menu.dart';
import 'package:zap/features/app_shell/widgets/home_greeting.dart';
import 'package:zap/features/app_shell/widgets/home_header_button.dart';
import 'package:zap/features/auth/services/auth/auth_service.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';

/// Minimal home app bar: wordmark (a greeting on the first run),
/// notifications bell and the avatar menu (profile, visibility, settings).
class HomeHeader extends ConsumerWidget {
  const HomeHeader({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unreadCount = ref.watch(unreadNotificationsCountProvider).value ?? 0;
    final auth = Zap.find<AuthService>();
    final title = HomeGreeting.showThisRun ? _greeting(auth) : 'Zap';

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space16,
        AppTokens.space8,
        AppTokens.space12,
        AppTokens.space8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: AppTokens.displayMd.copyWith(
                  color: AppTokens.textFor(context),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ),
          HomeHeaderButton(
            icon: LucideIcons.bell,
            tooltip: AppCopy.text('ui381d190f'),
            unreadCount: unreadCount,
            onTap: () => Zap.toNamed(AppRoutes.notifications),
          ),
          const SizedBox(width: AppTokens.space4),
          HomeAvatarMenu(
            auth: auth,
            device: Zap.maybeFind<DeviceService>(logOnFailure: false),
          ),
        ],
      ),
    );
  }

  static String _greeting(AuthService auth) {
    final user = auth.user;
    final name =
        user?.displayName?.split(' ').first ?? user?.email?.split('@').first;
    return name == null || name.isEmpty
        ? AppCopy.text('uiGreetingAnonymous')
        : AppCopy.text('uiGreetingNamed', [name]);
  }
}
