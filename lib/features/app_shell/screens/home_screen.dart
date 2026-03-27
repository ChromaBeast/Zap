import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/features/app_shell/widgets/home_header.dart';
import 'package:unishare_app/features/transfers/shared/services/networking/offline_nearby/offline_nearby_service.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer_controller_warmup_service.dart';
import 'package:unishare_app/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart';
import 'package:unishare_app/features/transfers/shared/widgets/discovery/discovery_mode_selector.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';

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
      if (_deferredContentReady) return;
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
          child: Column(
            children: [
              const HomeHeader(),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  padding: const EdgeInsets.fromLTRB(20, 6, 20, 112),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ActionButtonsSection(),
                      const SizedBox(height: 18),
                      const DiscoveryModeSelector(),
                      const DiscoveryModeBanner(),
                      if (_deferredContentReady) ...[
                        const SizedBox(height: 22),
                        const DevicePickerSection(),
                        const SizedBox(height: 20),
                        const ActiveTransfersSection(),
                      ],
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
