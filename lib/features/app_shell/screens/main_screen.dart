import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/screens/radar_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/core/theme/zap_tokens.dart';
import 'package:zap/core/widgets/widgets.dart';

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
    _lifecycleDebounce = Timer(const Duration(milliseconds: 500), () {
      final latest = _pendingState;
      if (latest == null) return;

      if (latest == AppLifecycleState.resumed) {
        ref.read(deviceServiceProvider).goOnline();
        final friends = ref.read(friendsServiceProvider);
        friends.ensureListening();
        friends.refreshPresence();
      } else if (latest == AppLifecycleState.paused ||
          latest == AppLifecycleState.inactive ||
          latest == AppLifecycleState.detached) {
        ref.read(deviceServiceProvider).goOffline();
        ref.read(friendsServiceProvider).stopListening();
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
    final List<Widget> pages = [
      const HomeScreen(),
      const RadarScreen(),
      const FriendsScreen(),
      const HistoryScreen(),
    ];

    return ListenableBuilder(
      listenable: themeState,
      builder: (context, _) {
        return ZapScaffold(
          ambient: AmbientMode.none,
          padding: EdgeInsets.zero,
          safeArea: false,
          extendBody: true,
          body: AppSignalBuilder(() => pages[controller.selectedIndex]),
          bottomNavigationBar: AppSignalBuilder(
            () {
              final badges = controller.navBadges.value;
              return ZapNavBar(
                currentIndex: controller.selectedIndex,
                onTap: controller.changeIndex,
                nearbyBadgeCount: badges.transferRequests,
                friendRequestCount: badges.friendsRequests,
                unseenTransferCount: badges.historyTabBadge,
              );
            },
          ),
        );
      },
    );
  }
}
