import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/core/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/features/friend_share/controllers/friend_share_controller.dart';
import 'package:unishare_app/features/history/controllers/history_controller.dart';
import 'package:unishare_app/features/home/widgets/discovery/discovery_mode_banner.dart';
import 'package:unishare_app/features/home/widgets/discovery/discovery_mode_selector.dart';
import 'package:unishare_app/features/home/widgets/sections/action_buttons_section.dart';
import 'package:unishare_app/features/home/widgets/sections/active_transfers_section.dart';
import 'package:unishare_app/features/home/widgets/sections/device_picker_section.dart';
import 'package:unishare_app/features/home/widgets/sections/home_header.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';

/// HomeScreen - MainScreen's `GetBuilder<ThemeController>` drives full rebuilds.
/// Uses Theme.of(context) for all colors.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final OfflineNearbyService _offlineNearby;
  late bool _deferredContentReady;

  @override
  void initState() {
    super.initState();
    _offlineNearby = Get.find<OfflineNearbyService>();
    _deferredContentReady = _hasWarmHomeControllers;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _offlineNearby.startWatchingNearby();
      if (_deferredContentReady) {
        return;
      }
      unawaited(Future<void>(() async {
        if (!mounted) return;
        _warmHomeControllers();
        if (!mounted) return;
        setState(() {
          _deferredContentReady = true;
        });
      }));
    });
  }

  @override
  void dispose() {
    _offlineNearby.stopWatchingNearby(clearPeers: false);
    super.dispose();
  }

  bool get _hasWarmHomeControllers =>
      _hasResolved<LocalShareController>() &&
      _hasResolved<FriendShareController>() &&
      _hasResolved<RemoteShareController>() &&
      _hasResolved<HistoryController>();

  bool _hasResolved<T>() => Get.isRegistered<T>() && !Get.isPrepared<T>();

  void _warmHomeControllers() {
    Get.find<LocalShareController>();
    Get.find<FriendShareController>();
    Get.find<RemoteShareController>();
    Get.find<HistoryController>();
  }

  @override
  Widget build(BuildContext context) {
    Get.find<ThemeController>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              const SliverToBoxAdapter(child: HomeHeader()),
              const SliverToBoxAdapter(child: ActionButtonsSection()),
              const SliverToBoxAdapter(child: DiscoveryModeSelector()),
              const SliverToBoxAdapter(child: DiscoveryModeBanner()),
              if (_deferredContentReady)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 112),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      const ActiveTransfersSection(),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      const DevicePickerSection(),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
