import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/routes/app_routes.dart';
import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/services/auth_service.dart';
import 'package:unishare_app/features/remote_share/controllers/remote_share_controller.dart';
import 'package:unishare_app/features/home/widgets/active_transfers_section.dart';
import 'package:unishare_app/features/home/widgets/my_devices_section.dart';

/// HomeScreen with optimized Obx usage.
/// Each section now has its own localized Obx to minimize rebuilds.
class HomeScreen extends GetView<RemoteShareController> {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      body: _buildUnifiedDashboard(context),
      // Local sharing broadcast removed for now
      /* 
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => controller.startSharingFile(),
        backgroundColor: AppTheme.primaryColor,
        icon: const Icon(Icons.send_rounded, color: Colors.white),
        label:
            const Text('Broadcast File', style: TextStyle(color: Colors.white)),
        tooltip: 'Host a file for others to download',
      ),
      */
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

        // Simply return a CustomScrollView with sections
        return CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(16),
              sliver: SliverMainAxisGroup(
                slivers: [
                  // 1. Active Transfers Section
                  const ActiveTransfersSection(),

                  // 2. My Devices Section
                  const MyDevicesSection(),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
