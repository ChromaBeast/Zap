import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer_controller_warmup_service.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart';
import 'package:unishare_app/features/transfers/shared/widgets/discovery/discovery_mode_selector.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:unishare_app/features/app_shell/widgets/home_header.dart';

/// HomeScreen - MainScreen's `GetBuilder<ThemeController>` drives full rebuilds.
/// Uses Theme.of(context) for all colors.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final OfflineNearbyService _offlineNearby;
  late final TransferControllerWarmupService _warmupService;
  late bool _deferredContentReady;

  @override
  void initState() {
    super.initState();
    _offlineNearby = Get.find<OfflineNearbyService>();
    _warmupService = Get.find<TransferControllerWarmupService>();
    _deferredContentReady = _warmupService.hasWarmControllers;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _offlineNearby.startWatchingNearby();
      if (_deferredContentReady) {
        return;
      }
      unawaited(Future<void>(() async {
        if (!mounted) return;
        _warmupService.warmControllers();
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
              if (_deferredContentReady)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 112),
                  sliver: SliverMainAxisGroup(
                    slivers: [
                      const DevicePickerSection(),
                      const SliverToBoxAdapter(child: SizedBox(height: 24)),
                      const ActiveTransfersSection(),
                    ],
                  ),
                ),
              const SliverToBoxAdapter(child: ActionButtonsSection()),
              const SliverToBoxAdapter(child: DiscoveryModeSelector()),
              const SliverToBoxAdapter(child: DiscoveryModeBanner()),
            ],
          ),
        ),
      ),
    );
  }
}
