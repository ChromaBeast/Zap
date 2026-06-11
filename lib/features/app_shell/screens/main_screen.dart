import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/screens/radar_screen.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/shared/services/device/device_service.dart';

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
        final theme = Theme.of(context);
        return Scaffold(
          extendBody: true,
          body: AppSignalBuilder(() => pages[controller.selectedIndex]),
          bottomNavigationBar: SafeArea(
            minimum: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.cardColor.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: theme.dividerColor.withValues(alpha: 0.86),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 28,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30),
                child: AppSignalBuilder(
                  () {
                    final badges = controller.navBadges.value;
                    return NavigationBar(
                      height: 74,
                      backgroundColor: Colors.transparent,
                      selectedIndex: controller.selectedIndex,
                      onDestinationSelected: controller.changeIndex,
                      destinations: [
                        NavigationDestination(
                          icon: _badgeIcon(
                            icon: Icons.home_outlined,
                            count: badges.attentionTransfers,
                          ),
                          selectedIcon: _badgeIcon(
                            icon: Icons.home_rounded,
                            color: AppTheme.primaryColor,
                            count: badges.attentionTransfers,
                          ),
                          label: 'Home',
                        ),
                        NavigationDestination(
                          icon: const Icon(Icons.radar_outlined),
                          selectedIcon: Icon(
                            Icons.radar_rounded,
                            color: AppTheme.primaryColor,
                          ),
                          label: 'Radar',
                        ),
                        NavigationDestination(
                          icon: _badgeIcon(
                            icon: Icons.people_outline_rounded,
                            count: badges.friendsTabBadge,
                          ),
                          selectedIcon: _badgeIcon(
                            icon: Icons.people_alt_rounded,
                            color: AppTheme.primaryColor,
                            count: badges.friendsTabBadge,
                          ),
                          label: 'Friends',
                        ),
                        NavigationDestination(
                          icon: _badgeIcon(
                            icon: Icons.history_outlined,
                            count: badges.historyTabBadge,
                          ),
                          selectedIcon: _badgeIcon(
                            icon: Icons.history_rounded,
                            color: AppTheme.primaryColor,
                            count: badges.historyTabBadge,
                          ),
                          label: 'History',
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _badgeIcon({
    required IconData icon,
    required int count,
    Color? color,
  }) {
    final iconWidget = Icon(icon, color: color);
    if (count <= 0) return iconWidget;
    final label = count > 99 ? '99+' : '$count';
    return Badge(
      label: Text(label),
      alignment: Alignment.topRight,
      child: iconWidget,
    );
  }
}
