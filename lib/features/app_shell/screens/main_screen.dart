import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/core_providers.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/shared/state/app_runtime.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/core/widgets/widgets.dart';
import 'package:zap/app/routes/app_routes.dart';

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
            minimum: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: AppSignalBuilder(
              () {
                final badges = controller.navBadges.value;
                final items = [
                  (
                    icon: Icons.home_rounded,
                    outlineIcon: Icons.home_outlined,
                    label: 'Home',
                    count: badges.attentionTransfers,
                  ),
                  (
                    icon: Icons.people_alt_rounded,
                    outlineIcon: Icons.people_outline_rounded,
                    label: 'Friends',
                    count: badges.friendsTabBadge,
                  ),
                  (
                    icon: Icons.history_rounded,
                    outlineIcon: Icons.history_outlined,
                    label: 'History',
                    count: badges.historyTabBadge,
                  ),
                ];

                return Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(27),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                        child: Container(
                          height: 54,
                          decoration: BoxDecoration(
                            color: const Color(0xFF161B22).withValues(alpha: 0.65),
                            borderRadius: BorderRadius.circular(27),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.08),
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.2),
                                blurRadius: 16,
                                offset: const Offset(0, 8),
                              ),
                            ],
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: List.generate(items.length, (index) {
                              final item = items[index];
                              final isSelected = controller.selectedIndex == index;

                              return GestureDetector(
                                onTap: () => controller.changeIndex(index),
                                behavior: HitTestBehavior.opaque,
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 4),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 200),
                                    curve: Curves.easeInOut,
                                    width: 42,
                                    height: 42,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: isSelected
                                          ? const Color(0xFF2D3748).withValues(alpha: 0.8)
                                          : Colors.transparent,
                                    ),
                                    alignment: Alignment.center,
                                    child: _badgeIcon(
                                      icon: isSelected ? item.icon : item.outlineIcon,
                                      count: item.count,
                                      color: isSelected
                                          ? Colors.white
                                          : Colors.white.withValues(alpha: 0.45),
                                    ),
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () => _showQuickActions(context),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(27),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                          child: Container(
                            width: 54,
                            height: 54,
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary.withValues(alpha: 0.75),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: theme.colorScheme.primary.withValues(alpha: 0.2),
                                  blurRadius: 16,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: const Icon(
                              Icons.more_horiz_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withValues(alpha: 0.5),
      builder: (context) {
        final theme = Theme.of(context);
        return AppBottomSheet(
          title: 'Quick Actions',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppListTile(
                leading: Icon(Icons.cloud_upload_outlined, color: theme.colorScheme.primary),
                title: 'Send Files',
                subtitle: 'Share any file or media',
                onTap: () {
                  Navigator.pop(context);
                  ref.read(remoteShareWorkflowProvider).beginUnifiedSendFlow();
                },
              ),
              const Divider(height: 1),
              AppListTile(
                leading: Icon(Icons.qr_code_rounded, color: theme.colorScheme.primary),
                title: 'Receive Files',
                subtitle: 'Show QR code to connect',
                onTap: () {
                  Navigator.pop(context);
                  Zap.toNamed(AppRoutes.showQr);
                },
              ),
              const Divider(height: 1),
              AppListTile(
                leading: Icon(Icons.qr_code_scanner_rounded, color: theme.colorScheme.primary),
                title: 'Scan QR',
                subtitle: 'Scan a device QR to transfer',
                onTap: () {
                  Navigator.pop(context);
                  Zap.toNamed(AppRoutes.scanQr);
                },
              ),
              const Divider(height: 1),
              AppListTile(
                leading: Icon(Icons.settings_outlined, color: theme.colorScheme.primary),
                title: 'Settings',
                subtitle: 'Manage app preferences',
                onTap: () {
                  Navigator.pop(context);
                  Zap.toNamed(AppRoutes.settings);
                },
              ),
              const SizedBox(height: 16),
            ],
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
    final iconWidget = Icon(icon, color: color, size: 22);
    if (count <= 0) return iconWidget;
    final label = count > 99 ? '99+' : '$count';
    return Badge(
      label: Text(label),
      alignment: Alignment.topRight,
      child: iconWidget,
    );
  }
}
