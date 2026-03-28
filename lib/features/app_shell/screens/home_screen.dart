import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/app/theme/theme_controller.dart';
import 'package:unishare_app/features/app_shell/widgets/home_header.dart';
import 'package:unishare_app/features/transfers/shared/services/transfer_controller_warmup_service.dart';
import 'package:unishare_app/features/transfers/shared/widgets/discovery/discovery_mode_banner.dart';
import 'package:unishare_app/features/transfers/shared/widgets/discovery/discovery_mode_selector.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/action_buttons_section.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/active_transfers_section.dart';
import 'package:unishare_app/features/transfers/shared/widgets/sections/device_picker_section.dart';
import 'package:unishare_app/shared/widgets/surfaces/app_screen_background.dart';
import 'package:unishare_app/shared/widgets/surfaces/responsive_content.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final TransferControllerWarmupService _warmupService;
  late bool _deferredContentReady;

  @override
  void initState() {
    super.initState();
    _warmupService = Get.find<TransferControllerWarmupService>();
    _deferredContentReady = _warmupService.hasWarmControllers;
    WidgetsBinding.instance.addPostFrameCallback((_) {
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
  Widget build(BuildContext context) {
    Get.find<ThemeController>();

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppScreenBackground(
        child: SafeArea(
          child: Column(
            children: [
              const ResponsiveContent(
                padding: EdgeInsets.zero,
                child: HomeHeader(),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  child: ResponsiveContent(
                    child: _HomeBodyContent(
                      deferredContentReady: _deferredContentReady,
                    ),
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

class _HomeBodyContent extends StatelessWidget {
  final bool deferredContentReady;

  const _HomeBodyContent({required this.deferredContentReady});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final leftPane = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ActionButtonsSection(),
        const SizedBox(height: 18),
        const DiscoveryModeSelector(),
        const DiscoveryModeBanner(),
        if (deferredContentReady) ...[
          const SizedBox(height: 22),
          const DevicePickerSection(),
        ],
      ],
    );

    final rightPane = deferredContentReady
        ? const Padding(
            padding: EdgeInsets.only(top: 22),
            child: ActiveTransfersSection(),
          )
        : const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 6, 0, 112),
      child: appUsesTwoPaneLayout(width)
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(flex: 11, child: leftPane),
                const SizedBox(width: 24),
                Expanded(flex: 9, child: rightPane),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leftPane,
                if (deferredContentReady) ...[
                  const SizedBox(height: 20),
                  rightPane,
                ],
              ],
            ),
    );
  }
}
