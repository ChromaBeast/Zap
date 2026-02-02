import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/home/widgets/current_sharing_status.dart';
import 'package:unishare_app/features/home/widgets/active_transfers_section.dart';
import 'package:unishare_app/features/home/widgets/nearby_downloads_section.dart';
import 'package:unishare_app/features/home/widgets/my_devices_section.dart';

/// HomeScreen with optimized Obx usage.
/// Each section now has its own localized Obx to minimize rebuilds.
class HomeScreen extends GetView<LocalShareController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildUnifiedDashboard(context),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.startSharingFile(),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.send_rounded, color: Colors.white),
        label:
            const Text('Broadcast File', style: TextStyle(color: Colors.white)),
        tooltip: 'Host a file for others to download',
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Text(
        'UniShare',
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: AppTheme.primaryColor,
            ),
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          color: AppTheme.textSecondary,
          onPressed: () {
            Get.find<AuthService>().signOut();
            Get.offAllNamed(AppRoutes.login);
          },
        ),
      ],
    );
  }

  Widget _buildUnifiedDashboard(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 800;

        // Pull-to-refresh wraps the entire scrollable content
        return RefreshIndicator(
          onRefresh: () => controller.refreshDiscovery(),
          color: AppTheme.primaryColor,
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(16),
                sliver: SliverMainAxisGroup(
                  slivers: [
                    // 1. Current Hosting Status (has its own Obx)
                    const CurrentSharingStatus(),

                    // 2. Active Transfers Section (has its own Obx)
                    const ActiveTransfersSection(),

                    // 3. Nearby Shares (has its own Obx)
                    NearbyDownloadsSection(isWide: isWide),

                    // 4. My Devices (has its own Obx)
                    const MyDevicesSection(),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
