import 'dart:async';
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
  AppLifecycleState? _pendingState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _lifecycleDebounce?.cancel();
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
      AppLifecycleState.detached || AppLifecycleState.hidden =>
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
        final webrtc = Zap.isRegistered<WebRTCManager>()
            ? Zap.find<WebRTCManager>()
            : null;
        final hasActive = webrtc != null && webrtc.hasActiveTransfers;
        if (!hasActive) {
          ref.read(deviceServiceProvider).goOffline();
          ref.read(friendsServiceProvider).stopListening();
        } else if (!AppPlatform.isIOS) {
          AppToast.info(
            'Transfer running in background',
            detail:
                'iOS allows up to ~30 seconds â keep the app open for large files.',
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
        final useSideNav =
            appWidthSizeFor(MediaQuery.sizeOf(context).width) ==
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


