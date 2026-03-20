import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/services/discovery/discovery_service.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/features/home/widgets/discovery/discovery_mode_banner.dart';
import 'package:unishare_app/features/home/widgets/discovery/discovery_mode_selector.dart';
import 'package:unishare_app/features/home/widgets/sections/action_buttons_section.dart';
import 'package:unishare_app/features/home/widgets/sections/active_transfers_section.dart';
import 'package:unishare_app/features/home/widgets/sections/device_picker_section.dart';
import 'package:unishare_app/features/home/widgets/sections/home_header.dart';

/// HomeScreen - MainScreen's `GetBuilder<ThemeController>` drives full rebuilds.
/// Uses Theme.of(context) for all colors.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final DiscoveryService _discovery;

  @override
  void initState() {
    super.initState();
    _discovery = Get.find<DiscoveryService>();
    _discovery.startWatchingNearby();
  }

  @override
  void dispose() {
    _discovery.stopWatchingNearby();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    Get.find<ThemeController>();
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: HomeHeader()),
            const SliverToBoxAdapter(child: ActionButtonsSection()),
            const SliverToBoxAdapter(child: DiscoveryModeSelector()),
            const SliverToBoxAdapter(child: DiscoveryModeBanner()),
            SliverPadding(
              padding: const EdgeInsets.all(20),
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
    );
  }
}
