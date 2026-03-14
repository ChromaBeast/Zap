import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/active_transfers_section.dart';
import 'package:unishare_app/features/home/widgets/device_picker_section.dart';
import 'package:unishare_app/features/home/widgets/home_header.dart';
import 'package:unishare_app/features/home/widgets/action_buttons_section.dart';
import 'package:unishare_app/features/home/widgets/discovery_mode_selector.dart';
import 'package:unishare_app/features/home/widgets/discovery_mode_banner.dart';

/// HomeScreen — MainScreen's `GetBuilder<ThemeController>` drives full rebuilds.
/// Uses Theme.of(context) for all colors.
class HomeScreen extends GetView<RemoteShareController> {
  const HomeScreen({super.key});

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
