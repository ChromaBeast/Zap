import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/app_shell/widgets/home_body_content.dart';
import 'package:zap/features/app_shell/widgets/home_header.dart';
import 'package:zap/features/friends/services/friends/friends_service.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/remote_share/controllers/remote_share_workflow.dart';
import 'package:zap/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:zap/features/transfers/shared/services/transfer_workflow_warmup_service.dart';
import 'package:zap/shared/services/device/device_service.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/surfaces/app_screen_background.dart';
import 'package:zap/shared/widgets/surfaces/responsive_content.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen>
    with WidgetsBindingObserver {
  late final TransferWorkflowWarmupService _warmupService;
  late bool _warmupReady;
  bool _scrolled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _warmupService = ref.read(transferWorkflowWarmupServiceProvider);
    _warmupReady = _warmupService.hasWarmControllers;
    _logCriticalHomeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startHomeWarmups());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_warmupService.warmConnectivity());
      });
    }
  }

  void _startHomeWarmups() {
    if (!mounted) return;
    unawaited(_warmupService.warmConnectivity());
    if (_warmupReady) return;
    unawaited(_warmupService.warmControllers().whenComplete(() {
      if (mounted) setState(() => _warmupReady = true);
    }));
  }

  void _logCriticalHomeDependencies() {
    final checks = <String, bool>{
      'LocalNearbyService': Zap.isRegistered<LocalNearbyService>(),
      'RemoteShareWorkflow': Zap.isRegistered<RemoteShareWorkflow>(),
      'FriendsService': Zap.isRegistered<FriendsService>(),
      'HistoryFeatureState': Zap.isRegistered<HistoryFeatureState>(),
      'DeviceService': Zap.isRegistered<DeviceService>(),
    };
    Zap.log('Auth lifecycle: Home dependency snapshot => $checks');
  }

  bool _onScroll(ScrollUpdateNotification notification) {
    if (notification.depth != 0) return false;
    final scrolled = notification.metrics.pixels > 0;
    if (scrolled != _scrolled) setState(() => _scrolled = scrolled);
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Pinned header; a hairline fades in once content scrolls under.
              AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _scrolled
                          ? AppTokens.subtleBorderFor(context)
                          : Colors.transparent,
                    ),
                  ),
                ),
                child: const ResponsiveContent(
                  padding: EdgeInsets.zero,
                  child: HomeHeader(),
                ),
              ),
              Expanded(
                child: NotificationListener<ScrollUpdateNotification>(
                  onNotification: _onScroll,
                  child: CustomScrollView(
                    physics: switch (Theme.of(context).platform) {
                      TargetPlatform.iOS ||
                      TargetPlatform.android =>
                        const BouncingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                      _ => const ClampingScrollPhysics(
                          parent: AlwaysScrollableScrollPhysics(),
                        ),
                    },
                    slivers: [
                      SliverPadding(
                        // The scaffold extends the body under the bottom nav,
                        // so its height arrives as bottom padding.
                        padding: EdgeInsets.only(
                          bottom: MediaQuery.paddingOf(context).bottom +
                              AppTokens.space24,
                        ),
                        sliver: SliverToBoxAdapter(
                          child: ResponsiveContent(
                            child: HomeBodyContent(warmupReady: _warmupReady),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
