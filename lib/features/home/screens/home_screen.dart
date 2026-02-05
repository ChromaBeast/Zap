import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/theme/app_theme.dart';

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
    return Scaffold(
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
            const SliverToBoxAdapter(
                child: SizedBox(height: 80)), // Bottom padding
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 20,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: NavigationBar(
        height: 70,
        elevation: 0,
        backgroundColor: AppTheme.surfaceColor,
        indicatorColor: AppTheme.primaryColor.withValues(alpha: 0.1),
        selectedIndex: 0,
        onDestinationSelected: (index) {
          if (index == 1) {
            Get.toNamed(AppRoutes.friends);
          } else if (index == 2) {
            Get.toNamed(AppRoutes.history);
          }
        },
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home, color: AppTheme.primaryColor),
              label: 'Home'),
          NavigationDestination(
              icon: Icon(Icons.people_outline),
              selectedIcon: Icon(Icons.people, color: AppTheme.primaryColor),
              label: 'Friends'),
          NavigationDestination(
              icon: Icon(Icons.history_outlined),
              selectedIcon: Icon(Icons.history, color: AppTheme.primaryColor),
              label: 'History'),
        ],
      ),
    );
  }
}
