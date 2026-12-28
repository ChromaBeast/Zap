import 'package:zap/l10n/app_copy.dart';
import 'dart:async';
import 'package:get_storage/get_storage.dart';
import 'package:zap/features/app_shell/controllers/desktop_drop_handler.dart';
import 'package:zap/features/app_shell/controllers/desktop_shell_controller.dart';
import 'package:zap/features/app_shell/widgets/desktop_drop_target.dart';
import 'package:zap/shared/services/system/desktop/desktop_integration_service.dart';
import 'package:zap/shared/services/system/desktop/macos_desktop_service.dart';
import 'package:zap/app/routes/app_routes.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/shared/services/device/foreground_service_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/app/providers/session_providers.dart';
import 'package:zap/features/app_shell/controllers/main_shell_state.dart';
import 'package:zap/features/app_shell/screens/home_screen.dart';
import 'package:zap/features/app_shell/widgets/active_transfer_strip.dart';
import 'package:zap/features/app_shell/widgets/lazy_tab_stack.dart';
import 'package:zap/features/app_shell/widgets/main_screen_navigation.dart';
import 'package:zap/features/app_shell/widgets/quick_actions_sheet.dart';
import 'package:zap/features/friends/screens/friends_screen.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/screens/history_screen.dart';
import 'package:zap/features/transfers/shared/services/networking/webrtc/webrtc_manager.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/core/widgets/app_toast.dart';

class MainScreen extends ConsumerStatefulWidget {
  const MainScreen({super.key});

  @override
  ConsumerState<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends ConsumerState<MainScreen>
    with WidgetsBindingObserver {
  Timer? _lifecycleDebounce;
  DesktopShellController? _desktop;
  MacOSDesktopService? _mac;
  late final DesktopDropHandler _drops = DesktopDropHandler(() => context);
  AppLifecycleState? _pendingState;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (AppPlatform.isMacOS) _attachMacMenu();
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

  void _attachMacMenu() {
    final mac = Zap.maybeFind<MacOSDesktopService>();
    if (mac == null) return;
    mac.onNavigate = ref.read(mainShellStateProvider).changeIndex;
    mac.onSendFiles = () {
      final workflow = Zap.maybeFind<RemoteShareWorkflow>();
      if (workflow != null) unawaited(workflow.beginUnifiedSendFlow());
    };
    mac.onSettings = () => Zap.toNamed(AppRoutes.settings);
    _mac = mac;
  }

  @override
  void dispose() {
    _mac
      ?..onNavigate = null
      ..onSendFiles = null
      ..onSettings = null;
    _lifecycleDebounce?.cancel();
    _desktop?.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// The user may have gone hidden on another device while this one slept.
  Future<void> _goOnlineWithCurrentVisibility(FriendsService friends) async {
    final confirmed = await friends.refreshOnlineStatusSharing();
    // A quick switch away again must not leave the device online.
    if (!mounted || _pendingState != AppLifecycleState.resumed) return;
    await ref
        .read(deviceServiceProvider)
        .goOnline(visibilityConfirmed: confirmed);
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
        final friends = ref.read(friendsServiceProvider);
        unawaited(_goOnlineWithCurrentVisibility(friends));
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
    final List<Widget> pages = const [
      HomeScreen(),
      FriendsScreen(),
      HistoryScreen(),
    ];

    return DesktopDropTarget(
      onPaths: (paths) => unawaited(_drops.handle(paths)),
      label: AppCopy.text('ui5d0f1e01'),
      child: AppSignalBuilder(
        () => MainScreenNavigation(
          storage:
              Zap.isRegistered<GetStorage>() ? Zap.find<GetStorage>() : null,
          selectedIndex: controller.selectedIndex,
          onTabSelected: controller.changeIndex,
          onQuickActions: () => QuickActionsSheet.show(context),
          badges: controller.navBadges.value,
          bottomAccessory: ActiveTransferStrip(
            visible: controller.selectedIndex != MainShellState.homeIndex,
            onOpen: controller.showHome,
          ),
          child: LazyTabStack(
            index: controller.selectedIndex,
            children: pages,
          ),
        ),
      ),
    );
  }
}
