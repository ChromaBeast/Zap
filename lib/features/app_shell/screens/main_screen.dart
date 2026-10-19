import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:zap/features/app_shell/controllers/desktop_shell_controller.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_bar.dart';
import 'package:zap/features/app_shell/widgets/main_screen_nav_rail.dart';
import 'package:zap/features/app_shell/widgets/quick_actions_sheet.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/app_toast.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with WidgetsBindingObserver {
  Timer? _lifecycleDebounce;
  DesktopShellController? _desktop;
  AppLifecycleState? _pendingState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppPlatform.isWindows &&
        Zap.isRegistered<DesktopIntegrationService>()) {
      _desktop = DesktopShellController(
          () => context, Zap.find<DesktopIntegrationService>());
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          ref.read(remoteShareWorkflowProvider);
          _desktop?.attach();
        }
      });
    }
  }

  @override
  void dispose() {
    _lifecycleDebounce?.cancel();
    _desktop?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _scheduleLifecycleUpdate(AppLifecycleState state) {
    _pendingState = state;
    _lifecycleDebounce?.cancel();

    // Use a longer grace period for paused/inactive so brief app switching
    // (e.g., file picker, permission prompt, authenticator app) does not
    // tear down network listeners and trigger expensive reconnects.
    final duration = switch (state) {
      AppLifecycleState.resumed => const Duration(milliseconds: 250),
      AppLifecycleState.paused => const Duration(seconds: 15),
      AppLifecycleState.inactive => const Duration(seconds: 5),
      AppLifecycleState.detached ||
      AppLifecycleState.hidden =>
        const Duration(milliseconds: 500),
    };

    _lifecycleDebounce = Timer(duration, () {
      final latest = _pendingState;
      if (latest == null) return;

      if (latest == AppLifecycleState.resumed) {
        ref.read(deviceServiceProvider).goOnline();
        final friends = ref.read(friendsServiceProvider);
        friends.ensureListening();
        friends.refreshPresence();
      } else if (latest == AppLifecycleState.paused ||
          latest == AppLifecycleState.inactive ||
          latest == AppLifecycleState.detached ||
          latest == AppLifecycleState.hidden) {
        if (AppPlatform.isWindows || AppPlatform.isMacOS) return;
        final webrtc = Zap.isRegistered<WebRTCManager>()
            ? Zap.find<WebRTCManager>()
            : null;
        final hasActive = ForegroundServiceManager.isRunning ||
            (webrtc != null && webrtc.hasActiveTransfers);
        if (!hasActive) {
          ref.read(deviceServiceProvider).goOffline();
          ref.read(friendsServiceProvider).stopListening();
        } else if (AppPlatform.isIOS) {
          AppToast.info(
            AppCopy.text('uiba669c74'),
            detail: AppCopy.text('uic60cabbb'),
          );
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _scheduleLifecycleUpdate(state);
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appShellServicesProvider);
    final MainShellState controller = ref.watch(mainShellStateProvider);
    final themeState = ref.watch(themeSettingsProvider);
    final List<Widget> pages = const [
      HomeScreen(),
      FriendsScreen(),
      HistoryScreen(),
    ];

    return ListenableBuilder(
      listenable: themeState,
      builder: (context, _) {
        // Side rail at the expanded breakpoint; floating pill below it.
        final useSideNav = appWidthSizeFor(MediaQuery.sizeOf(context).width) ==
            AppWidthSize.expanded;
        final page = AppSignalBuilder(() => pages[controller.selectedIndex]);
        return Scaffold(
          extendBody: true,
          body: useSideNav
              ? Row(
                  children: [
                    MainScreenNavRail(
                      selectedIndex: controller.selectedIndex,
                      onTabSelected: controller.changeIndex,
                      onQuickActions: () => QuickActionsSheet.show(context),
                      badges: controller.navBadges.value,
                    ),
                    Expanded(child: page),
                  ],
                )
              : page,
          bottomNavigationBar: useSideNav
              ? null
              : AppSignalBuilder(
                  () => MainScreenNavBar(
                    selectedIndex: controller.selectedIndex,
                    onTabSelected: controller.changeIndex,
                    onQuickActions: () => QuickActionsSheet.show(context),
                    badges: controller.navBadges.value,
                  ),
                ),
        );
      },
    );
  }
}
