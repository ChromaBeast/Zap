import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:zap/app/theme/app_theme.dart';
import 'package:zap/app/theme/theme_controller.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/app_shell/controllers/main_controller.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/screens/radar_screen.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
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
        if (Get.isRegistered<DeviceService>()) {
          Get.find<DeviceService>().goOnline();
        }
        if (Get.isRegistered<FriendsService>()) {
          final friends = Get.find<FriendsService>();
          friends.ensureListening();
          friends.refreshPresence();
        }
      } else if (latest == AppLifecycleState.paused ||
          latest == AppLifecycleState.inactive ||
          latest == AppLifecycleState.detached) {
        if (Get.isRegistered<DeviceService>()) {
          Get.find<DeviceService>().goOffline();
        }
        if (Get.isRegistered<FriendsService>()) {
          Get.find<FriendsService>().stopListening();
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
    final MainController controller = Get.find<MainController>();
    final List<Widget> pages = [
      const HomeScreen(),
      const RadarScreen(),
      const FriendsScreen(),
      const HistoryScreen(),
    ];

    return GetBuilder<ThemeController>(
      builder: (_) {
        final theme = Theme.of(context);
        return Scaffold(
          extendBody: true,
          body: Obx(() => pages[controller.selectedIndex]),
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
                child: Obx(
                  () => NavigationBar(
                    height: 74,
                    backgroundColor: Colors.transparent,
                    selectedIndex: controller.selectedIndex,
                    onDestinationSelected: controller.changeIndex,
                    destinations: [
                      NavigationDestination(
                        icon: const Icon(Icons.home_outlined),
                        selectedIcon: Icon(
                          Icons.home_rounded,
                          color: AppTheme.primaryColor,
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
                        icon: const Icon(Icons.people_outline_rounded),
                        selectedIcon: Icon(
                          Icons.people_alt_rounded,
                          color: AppTheme.primaryColor,
                        ),
                        label: 'Friends',
                      ),
                      NavigationDestination(
                        icon: const Icon(Icons.history_outlined),
                        selectedIcon: Icon(
                          Icons.history_rounded,
                          color: AppTheme.primaryColor,
                        ),
                        label: 'History',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
