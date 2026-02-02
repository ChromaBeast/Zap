import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:unishare_app/core/theme/app_theme.dart';
import 'package:unishare_app/core/widgets/app_card.dart';
import 'package:unishare_app/core/widgets/app_loading.dart';
import 'package:unishare_app/features/local_share/controllers/local_share_controller.dart';
import 'package:unishare_app/features/home/widgets/nearby_device_item.dart';

/// Reusable widget for displaying nearby downloads section.
/// Uses its own Obx to minimize rebuilds.
class NearbyDownloadsSection extends StatelessWidget {
  final bool isWide;

  const NearbyDownloadsSection({super.key, required this.isWide});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<LocalShareController>();

    return SliverMainAxisGroup(
      slivers: [
        SliverToBoxAdapter(
          child: _buildSectionHeader(
              context, 'Nearby Downloads', Icons.download_rounded),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 16)),
        Obx(() => _buildContent(context, controller)),
        const SliverToBoxAdapter(child: SizedBox(height: 32)),
      ],
    );
  }

  Widget _buildContent(BuildContext context, LocalShareController controller) {
    final nearbyDevices = controller.discoveredServices;

    if (controller.isLoading && nearbyDevices.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: AppLoading(message: 'Searching for nearby files...'),
        ),
      );
    }

    if (nearbyDevices.isEmpty) {
      return SliverToBoxAdapter(
        child: _buildEmptyState(
          'No files being shared nearby.\nTap "Broadcast File" to share.',
          Icons.radar,
        ),
      );
    }

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isWide ? 3 : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        mainAxisExtent: 80,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => NearbyDeviceItem(
          service: nearbyDevices[index],
          onDownload: () => controller.downloadFile(nearbyDevices[index]),
        ),
        childCount: nearbyDevices.length,
      ),
    );
  }

  Widget _buildSectionHeader(
      BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppTheme.primaryColor),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(String message, IconData icon) {
    return AppCard(
      padding: const EdgeInsets.all(24),
      child: Center(
        child: Column(
          children: [
            Icon(icon,
                size: 48, color: AppTheme.textSecondary.withValues(alpha: 0.3)),
            const SizedBox(height: 16),
            Text(
              message,
              style: TextStyle(color: AppTheme.textSecondary),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
