import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/theme/theme_controller.dart';

import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/active_transfers_section.dart';
import 'package:unishare_app/features/home/widgets/my_devices_section.dart';
import 'package:unishare_app/features/home/widgets/home_header.dart';
import 'package:unishare_app/features/home/widgets/action_buttons_section.dart';

/// HomeScreen with optimized Obx usage.
/// Each section now has its own localized Obx to minimize rebuilds.
class HomeScreen extends GetView<RemoteShareController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<ThemeController>(
      builder: (themeCtrl) => Scaffold(
        backgroundColor: AppTheme.surfaceColor,
      body: SafeArea(
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            const SliverToBoxAdapter(child: HomeHeader()),
            const SliverToBoxAdapter(child: ActionButtonsSection()),
            SliverPadding(
              padding: const EdgeInsets.all(20),
              sliver: SliverMainAxisGroup(
                slivers: [
                  const ActiveTransfersSection(),
                  const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  const MyDevicesSection(),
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
